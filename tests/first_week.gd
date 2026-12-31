extends SceneTree
const Life=preload("res://code/life.gd")
const Nursery=Life.Nursery
const Age=Life.Age
const Archive=preload("res://code/archive.gd")
func _initialize():
	if OS.get_environment("BRISA_TEST_PROFILE")!="isolated":
		quit(2)
		return
	if Archive.load_slot(84):
		quit(3)
		return
	var l=Life.new()
	l.start()
	l.switch_to(l.s.greenvale_family+1)
	assert(l.s.autonomy and l.s.aging)
	var family=l.household().id
	var id=l.player().id
	var due=l.s.time+Nursery.TERM
	assert(Nursery.request(l,"Sol",false))
	assert(Nursery.Birth.toggle(l))
	var at_cot=0
	for i in Nursery.TERM:
		assert(l.s.people.size()==300)
		assert(l.s.people[id].trimester==i/Nursery.DAY+1)
		l.tick()
		if Nursery.Birth.ready(l.player()): at_cot+=1
		if i==2134:
			assert(Archive.save(84,l.s,"Ciclo"))
			var recovered=Archive.load_slot(84)
			assert(recovered and not recovered.recovered)
			l.s=recovered.state
			Archive.remove(84)
			assert(l.s.expected[family].return_home)
	var baby=l.s.people.back()
	assert(l.s.time==due and baby.id==300 and baby.family==family and baby.minutes_old==0)
	assert(l.s.people.size()==301 and not l.player().has("trimester"))
	assert(at_cot>0 and l.player().tasks.front().at_birth)
	print("TERM_OK ",Nursery.TERM," AUTONOMY_ON SAVE_OK")
	for i in 3*Nursery.DAY:
		assert(Age.stage(baby)==Age.NEWBORN)
		l.tick()
	assert(l.s.time==due+3*Nursery.DAY and baby.minutes_old==3*Nursery.DAY)
	assert(Age.stage(baby)==Age.BABY and baby.care_count>0)
	assert(baby.first_arms==id and not Nursery.Birth.eligible(baby))
	print("BIRTH_AUTONOMY_OK WAIT_MINUTES ",at_cot," FIRST_ARMS ",id)
	print("BABY_OK ",baby.minutes_old," CARE_COUNT ",baby.care_count," MEMBERS ",l.s.people.size())
	quit()
