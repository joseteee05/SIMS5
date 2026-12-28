extends SceneTree
const Life=preload("res://code/life.gd")

func _init():
	var count=0
	for difficulty in [.65,1.,1.4]:
		for child_count in [1,2]:
			var l=Life.new()
			l.start()
			l.s.difficulty=difficulty
			for i in child_count: assert(l.Nursery.request(l,["Sol","Mar"][i],true))
			var minimum=100.
			var zeros=0
			for minute in 6*1440:
				l.tick()
				for id in l.s.little_ones:
					var f=l.s.people[id].needs[0]
					minimum=minf(minimum,f)
					if f<=0: zeros+=1
			var cares=[]
			for id in l.s.little_ones:
				assert(l.s.people[id].minutes_old==6*1440 and l.s.people[id].care_count>0)
				cares.append(l.s.people[id].care_count)
			count+=1
			print("DIFFICULTY ",difficulty," CHILDREN ",child_count," FEED_MIN ",minimum," EMPTY_MIN ",zeros," CARE ",cares)
	print("CASES_OK ",count)
	quit()
