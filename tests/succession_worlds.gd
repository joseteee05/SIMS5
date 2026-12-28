extends SceneTree

const Life=preload("res://code/life.gd")
const Legacy=Life.Legacy
const Save=preload("res://code/archive.gd")

# Test each initial map in turn. Age the households' title holders together
# to exercise serialisation of many simultaneous transfers at midnight.
func _initialize():
	if OS.get_environment("BRISA_TEST_PROFILE")!="isolated" or Save.load_slot(86):
		quit(2)
		return
	var transfers=0
	for world in 6:
		var l=Life.new()
		l.start(world)
		l.s.autonomy=false
		var plans=[]
		for h in l.s.homes:
			var original=Legacy.owner(h)
			var p=l.s.people[original]
			var id=h.members[1]
			l.switch_to(original)
			assert(Legacy.name_heir(l,id))
			p.age=Legacy.lifetime(p)-1
			p.birthday=1
			plans.append([original,id,h.money-16-h.members.size()*3,h.world,h.lot])
		l.switch_to(0)
		l.s.time=1439
		l.tick()
		assert(Save.save(86,l.s,"Sucesión simultánea"))
		var slot=Save.load_slot(86)
		assert(slot and not slot.recovered)
		l.s=slot.state
		Save.remove(86)
		assert(l.s.active==1 and l.world()==world)
		for h in l.s.homes:
			var plan=plans[h.id]
			var record=h.succession.front()
			assert(not l.s.people[plan[0]].alive and plan[0] not in h.members)
			assert(l.s.people[plan[1]].alive and Legacy.owner(h)==plan[1])
			assert(h.money==plan[2] and h.world==plan[3] and h.lot==plan[4])
			assert(h.succession.size()==1 and record.from==plan[0] and record.to==plan[1])
			assert(record.lot==plan[4] and record.world==plan[3] and record.balance==plan[2])
			transfers+=1
		print("ESTATES_MAP_OK ",world)
	print("ESTATES_TOTAL_OK ",transfers)
	quit()
