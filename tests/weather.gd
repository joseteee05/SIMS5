extends SceneTree
const C=preload("res://code/climate.gd")
const Life=preload("res://code/life.gd")
const Archive=preload("res://code/archive.gd")
func _initialize(): check.call_deferred()

func check():
	var kinds={}
	for length in [7,14,28]:
		for world in 6:
			for slot in range(24*length):
				var time=slot*C.FRONT+61
				var sample=C.frame(world,time,length)
				assert(sample==C.frame(world,time,length))
				assert(sample.kind==C.front(world,slot,length))
				assert(sample.season in range(4) and sample.rise<720 and sample.set>720)
				assert(sample.day>=0. and sample.day<=1. and sample.wet>=sample.water)
				assert(sample.temp>= -22 and sample.temp<=45)
				if world in [1,5]: assert(sample.kind not in [C.HAIL,C.SNOW])
				if sample.kind==C.SNOW: assert(sample.temp<=0)
				if sample.kind==C.HEAT: assert(sample.temp>=35)
				kinds[sample.kind]=true
	assert(kinds.size()==9)
	for early in [67,333,1188,1260]:
		var f=C.frame(2,early,7)
		var next=C.frame(2,early+1,7)
		assert(absf(next.day-f.day)<.025)
	assert(C.frame(2,6*240+5,7).wet>.9)
	assert(C.frame(2,6*240+180,7).wet==0.)
	print("FRONTS_OK 7056 SEASONS_OK WETNESS_OK")
	var l=Life.new()
	l.start(2)
	l.s.time=5*C.FRONT-1
	l.s.autonomy=false
	var expected=l.forecast(100)
	l.tick()
	assert(l.s.weather==C.STORM)
	assert(l.forecast(99)==expected)
	assert(l.forecast()!=C.frame(5,l.s.time,7))
	var p=l.player()
	var a=p.duplicate(true)
	var b=p.duplicate(true)
	b.occasion=7
	C.expose(a,C.SNOW)
	C.expose(b,C.SNOW)
	assert(a.needs[6]<b.needs[6])
	b.occasion=8
	C.expose(a,C.HEAT)
	C.expose(b,C.HEAT)
	assert(a.needs[1]<b.needs[1])
	var peer=l.s.people[1]
	peer.needs.fill(96.)
	peer.job= -1
	l.s.autonomy=true
	for i in 20:
		if peer.tasks: break
		l.plan(peer)
		l.s.time+=1
	assert(peer.tasks and peer.tasks[0].verb in ["Descansar","Resguardarse"])
	l.s.autonomy=false
	l.s.time=1209
	var start=p.pos
	l.queue(p,"Caminar",start+Vector3(10,0,0),1)
	var before=p.needs[6]
	l.tick()
	assert(p.pos.distance_to(start)<2.1 and before-p.needs[6]>2.)
	l.travel(5,1,false)
	assert(l.s.weather==l.forecast().kind)
	l.return_trip()
	assert(l.s.weather==C.STORM)
	if OS.get_environment("BRISA_TEST_PROFILE")=="isolated":
		assert(Archive.save(745,l.s,"Tiempo"))
		var future=l.forecast(715)
		l.s=Archive.load_slot(745).state
		assert(l.forecast(715)==future)
	print("WEATHER_SIM_OK EXPOSURE_OK REFUGE_OK")
	quit()
