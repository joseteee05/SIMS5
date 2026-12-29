extends SceneTree

# Optional endurance test. With --from-pregnancy, advance all 87 days one
# minute at a time, including the pregnancy and the entire nursery period
# through the third birthday. Only the short variant advances the initial age.
const Life=preload("res://code/life.gd")
const N=Life.Nursery
const Save=preload("res://code/archive.gd")

func _initialize():
	if OS.get_environment("BRISA_TEST_PROFILE")!="isolated" or Save.load_slot(97):
		quit(2)
		return
	var l=Life.new()
	l.start()
	l.switch_to(l.s.greenvale_family+1)
	var start=l.s.time
	var full="--from-pregnancy" in OS.get_cmdline_user_args()
	var family=l.household().id
	var id=l.s.people.size()
	assert(l.s.aging and l.s.autonomy and N.request(l,"Sol",not full))
	if not full:
		l.s.people[id].minutes_old=56*N.DAY-1
		l.tick()
		start=l.s.time
	var carers={}
	var distances=0.
	var days=[]
	var meals=100.
	var empty=0
	var count=0
	var loaded=0
	var mid=false
	var term=N.TERM if full else -56*N.DAY
	for minute in (term+84*N.DAY):
		l.tick()
		var age=l.s.time-start-term
		if age<0:
			assert(l.s.people.size()==id)
			continue
		var b=l.s.people[id]
		assert(b.alive and b.family==family and b.minutes_old==age)
		assert(b.age==age/(28*N.DAY))
		meals=minf(meals,b.needs[0])
		if b.needs[0]<=0.: empty+=1
		count=b.care_count
		var caretaker=N.caregiver(l,id)
		if caretaker and caretaker.tasks[0].has("outing"):
			var t=caretaker.tasks.front()
			assert(t.automatic and b.age>=2 and caretaker.age>=18)
			if not t.path and t.approach==0 and t.left==t.outing.total-3:
				carers[caretaker.id]=caretaker.name
				distances+=2.*t.outing.length
				mid=loaded<2
		if b.get("hug_days",0)>days.size():
			assert(b.hug_day==l.day() and b.hug_day not in days)
			days.append(b.hug_day)
		assert(b.get("hug_days",0)==days.size())
		if age%(7*N.DAY)==0:
			print("HUG_GROWTH_DAY ",age/N.DAY," DAYS ",days.size()," CARE ",count," LOW ",meals," ZERO ",empty)
		if mid or age%(14*N.DAY)==0:
			assert(Save.save(97,l.s,"Caminar en familia"))
			var copy=Save.load_slot(97)
			assert(copy and not copy.recovered and copy.state.time==l.s.time)
			l.s=copy.state
			Save.remove(97)
			if mid:
				loaded+=1
				assert(N.caregiver(l,id).tasks.front().has("outing"))
				mid=false
	var sol=l.s.people[id]
	print("HUG_YEAR ",l.s.time-start," DAYS ",days.size()," CARE ",count," LOW ",meals," ZERO ",empty," ROUTES_M ",distances," ADULTS ",carers.values()," RELOADS ",loaded)
	assert(sol.age==3 and days.size()>=3 and loaded==2 and sol.first_hug in carers)
	assert(l.s.time-start==(87 if full else 28)*N.DAY and empty==0)
	print("HUG_YEAR_OK ",l.s.time-start)
	quit()
