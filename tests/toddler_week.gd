extends SceneTree

# Enter toddlerhood at the first birthday, then let the household run on
# its own for a full week. Do not select actions, refill needs or skip time.
const Life=preload("res://code/life.gd")
const N=Life.Nursery
const Save=preload("res://code/archive.gd")

func _initialize():
	if OS.get_environment("BRISA_TEST_PROFILE")!="isolated" or Save.load_slot(95):
		quit(2)
		return
	var l=Life.new()
	l.start()
	l.switch_to(l.s.greenvale_family+1)
	var full="--from-pregnancy" in OS.get_cmdline_user_args()
	var initial=l.s.time
	var family_size=l.household().members.size()
	assert(l.s.aging and l.s.autonomy and N.request(l,"Sol",not full))
	if full:
		# Optional endurance run. Never edit the birth date or the clock.
		var minimum=100.
		for minute in (N.TERM+28*N.DAY):
			l.tick()
			var age=l.s.time-initial-N.TERM
			if age<0:
				assert(l.household().members.size()==family_size)
				continue
			var baby=l.s.people.back()
			assert(baby.family==l.household().id and baby.minutes_old==age)
			minimum=minf(minimum,baby.needs[0])
			if age%(7*N.DAY)==0:
				print("GROWTH_DAY ",age/N.DAY," CARE ",baby.care_count," LOW ",minimum)
		assert(minimum>0.)
	else:
		l.s.people.back().minutes_old=28*N.DAY-1
		l.tick()
	var sol=l.s.people.back()
	assert(sol.age==1 and l.household().members.size()==family_size+1)
	var previous_care=sol.care_count
	var start=l.s.time
	var days=[]
	var lowest=100.
	var reader=-1
	for day in 7:
		for minute in N.DAY:
			l.tick()
			lowest=minf(lowest,sol.needs[0])
			if sol.get("book_days",0)>days.size():
				assert(sol.book_day==l.day() and sol.book_day not in days)
				assert(sol.sleep_until==l.s.time+100)
				days.append(sol.book_day)
				if reader<0: reader=sol.first_reader
			assert(sol.get("book_days",0)==days.size())
			assert(sol.get("first_reader",-1)==reader)
		if day in [1,4,6]:
			assert(Save.save(95,l.s,"Una semana de cuentos"))
			var copy=Save.load_slot(95)
			assert(copy and not copy.recovered and copy.state.time==l.s.time)
			l.s=copy.state
			Save.remove(95)
			sol=l.s.people[sol.id]
		print("TODDLER_DAY ",day+1," BOOKS ",days.size()," CARE ",sol.care_count," LOW ",lowest)
	assert(l.s.time-start==7*N.DAY and sol.minutes_old==35*N.DAY)
	assert(days.size()>=3 and reader in l.household().members and lowest>0.)
	assert(sol.first_reader==reader and sol.book_days==days.size())
	print("TODDLER_WEEK_OK ",l.s.time-start," BOOK_DAYS ",days," CARE ",sol.care_count-previous_care," LOW ",lowest)
	if full:
		assert(l.s.time-initial==N.TERM+35*N.DAY)
		print("BIRTH_THROUGH_READING_OK ",l.s.time-initial," TOTAL_CARE ",sol.care_count)
	quit()
