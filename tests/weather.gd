extends SceneTree
const Snow=preload("res://code/snow.gd")
const C=preload("res://code/climate.gd")
const Life=preload("res://code/life.gd")
const Archive=preload("res://code/archive.gd")
func _initialize(): check.call_deferred()

func check():
	for length in [7,14,28]:
		var start=3*length*1440
		for world in 6:
			assert(Snow.depth(world,start,length)==0.)
			var maximum=0.
			for h in range(length*24+49):
				var t=start+h*60
				var depth=Snow.depth(world,t,length)
				assert(depth>=0. and depth<=Snow.LIMIT_MM)
				assert(absf(depth-Snow.depth(world,t+1,length))<1.)
				maximum=maxf(depth,maximum)
			assert((maximum==0.)==(world in [1,5]))
			assert(Snow.depth(world,4*length*1440+Snow.HISTORY,length)==0.)
	var first=21*1440+12*60
	var fresh=Snow.depth(4,first+60,7)
	var settled=Snow.depth(4,first+4*60,7)
	assert(Snow.depth(4,first,7)==0. and fresh>0. and fresh<settled)
	assert(Snow.depth(4,first+10*60,7)>0.)
	assert(Snow.depth(4,first+52*60,7)==0.)
	assert(Snow.driving(settled)<Snow.driving(fresh))
	assert(Snow.coverage(settled)>Snow.coverage(fresh))
	print("SNOW_ACCUMULATION_OK THAW_OK")
	var calendar=Life.new()
	for season in 4:
		for world in 6:
			calendar.start(world,season)
			assert(calendar.season()==season and calendar.day()==0)
			assert(calendar.forecast().kind==calendar.s.weather)
			assert(calendar.condition(world)==C.frame(world,calendar.climate_time(),7).kind)
			assert((calendar.player().get("occasion",0)==7)==(season==3 and world not in [1,5]))
			calendar.s.time+=7*1440
			assert(calendar.season()==(season+1)%4)
	calendar.start(4,3)
	var expected_snow=calendar.forecast()
	assert(expected_snow.kind==C.SNOW)
	if OS.get_environment("BRISA_TEST_PROFILE")=="isolated":
		assert(Archive.save(746,calendar.s,"Invierno"))
		calendar.s=Archive.load_slot(746).state
		assert(calendar.forecast()==expected_snow and calendar.season()==3)
		Archive.remove(746)
	calendar.s.erase("start_season")
	assert(calendar.season()==0)
	print("SEASON_START_OK LEGACY_CALENDAR_OK")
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
