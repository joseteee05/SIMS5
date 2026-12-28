extends SceneTree

# Optional endurance test. No jumps, no changes to needs, time or age.
const Life=preload("res://code/life.gd")
const Age=Life.Age
const N=Life.Nursery
const Save=preload("res://code/archive.gd")

func _initialize():
	if OS.get_environment("BRISA_TEST_PROFILE")!="isolated" or Save.load_slot(87):
		quit(2)
		return
	var l=Life.new()
	l.start()
	l.switch_to(l.s.greenvale_family+1)
	var start=l.s.time
	var home=l.household().id
	assert(l.s.aging and l.s.autonomy and N.request(l,"Sol",false))
	var count=0
	var growth=0
	var lowest=100.
	var empty=0
	var final_day=N.TERM/N.DAY+28
	for day in final_day:
		for minute in N.DAY:
			l.tick()
			var age=l.s.time-start-N.TERM
			if age<0:
				assert(l.s.people.size()==300)
				continue
			assert(l.s.people.size()==301 and l.s.people[300].family==home)
			var child=l.s.people[300]
			assert(child.minutes_old==age)
			assert(Age.stage(child)==(Age.NEWBORN if age<3*N.DAY else (Age.BABY if age<28*N.DAY else Age.TODDLER)))
			assert(child.care_count>=count)
			count=child.care_count
			growth=age
			lowest=minf(lowest,child.needs[0])
			if child.needs[0]<=0.: empty+=1
		if day in [0,5,16,24,30]:
			assert(Save.save(87,l.s,"Primer cumpleaños"))
			var copy=Save.load_slot(87)
			assert(copy and not copy.recovered and copy.state.time==l.s.time)
			l.s=copy.state
			Save.remove(87)
			print("BIRTHDAY_RELOAD_OK ",day+1," CARE ",count," LOW ",lowest," ZERO ",empty)
	var sol=l.s.people.back()
	assert(growth==28*N.DAY and l.s.time==start+31*N.DAY and count>0)
	assert(sol.age==1 and Age.stage(sol)==Age.TODDLER and sol.id in l.s.little_ones)
	assert(sol.id in l.household().members and N.STEP in N.options(sol))
	print("FIRST_BIRTHDAY_OK ",l.s.time-start," CARE ",count," LOW ",lowest," ZERO ",empty)
	quit()
