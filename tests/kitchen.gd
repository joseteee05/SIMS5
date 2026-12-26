extends SceneTree
const Life=preload("res://code/life.gd")
const Food=preload("res://code/kitchen.gd")
const Save=preload("res://code/archive.gd")
func _init():
	var l=Life.new()
	l.start()
	l.s.autonomy=false
	var h=l.household()
	var p=l.player()
	var names={}
	var costs=h.money
	assert(Food.recipes().size()==150)
	assert(not Food.order(l,14) and not Food.order(l,-1) and not Food.order(l,150))
	assert(Food.order(l,0))
	p.tasks.clear()
	assert(h.money==costs and not h.pantry and not h.fridge)
	h.money=1
	assert(not Food.order(l,0) and not Food.buy(l,Food.recipes()[0]))
	h.money=costs
	var first=Food.recipes()[0]
	assert(Food.buy(l,first,3) and h.money==costs-6 and Food.cost(h,first)==0)
	assert(Food.order(l,0))
	assert(Save.save(97,l.s,"Prueba de cocina"))
	var state=Save.load_slot(97).state
	assert(state.people[0].tasks[0].recipe==0 and state.homes[0].pantry.pan==3)
	Save.remove(97)
	for i in first.minutes: l.tick()
	assert(h.fridge.size()==1 and h.pantry.pan==2 and h.money==costs-6)
	p.needs[0]=10
	assert(l.queue(p,"Comer de casa",null,1))
	l.tick()
	assert(not h.fridge and p.needs[0]>50 and h.money==costs-6)
	p.skills[0]=900
	p.skills[1]=900
	for r in Food.recipes():
		assert(not names.has(r.name) and not r.items.is_empty() and r.level>=1 and r.level<=10)
		names[r.name]=true
		var quote=Food.cost(h,r)
		var before=h.money
		assert(Food.order(l,r.id))
		l.finish(p,p.tasks.pop_front())
		assert(h.money==before-quote and h.fridge.back().recipe==r.id)
	assert(h.cooked.size()==150)
	Food.expire(h,l.s.time+4320)
	assert(h.fridge.is_empty() and not Food.eat(l,p))
	h.money=100
	assert(Food.order(l,149))
	h.money=0
	l.finish(p,p.tasks.pop_front())
	assert(h.money==0 and not h.fridge)
	print("KITCHEN_OK ",names.size()," STORE_OK FRIDGE_OK")
	quit()
