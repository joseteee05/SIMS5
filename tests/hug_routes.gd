extends SceneTree

const Life=preload("res://code/life.gd")
const N=Life.Nursery
const Placement=preload("res://code/placement.gd")

# Reuse the same furniture layout. The different lots exercise the local
# coordinate transform and its rounding, not different house models.
func _initialize():
	var lots=0
	var detours=0
	var directions={}
	for world in 6:
		var l=Life.new()
		l.start(world)
		l.s.autonomy=false
		var adult=l.player()
		assert(N.request(l,"Sol",true))
		var b=l.s.people.back()
		b.minutes_old=56*N.DAY-1
		l.tick()
		var base=l.Use.FIXED.duplicate()
		for row in l.Use.BASE.home:
			base.append([row[0],Vector3(row[1],Placement.FLOOR,row[2]),0.,false])
		for lot in l.lots(world,"home"):
			lots+=1
			directions[l.Atlas.face(lot)]=true
			l.household().lot=lot
			adult.pos=l.Atlas.doorstep(lot)
			var key="%d/%d"%[world,lot]
			l.s.furniture[key]=[]
			var nav=l.Use.navigation(l,adult,lot,b.id)
			assert(N.care(l,adult,b.id,N.HUG))
			var original=adult.tasks.front().outing
			adult.tasks.clear()
			for x in [-.25,0.,.25,.5]:
				var e={"kind":3,"pos":Vector3(x,Placement.FLOOR,-1.),"turn":0.}
				assert(Placement.reason_for(e.kind,e.pos,e.turn,base)=="")
				assert(not l.Use.blocks_route(l,lot,e))
				var area=l.Use.Walk.obstacle(e.kind,e.pos,e.turn)
				assert(N.Outing.blocks(original,area,lot,nav.room.inverse()))
				l.s.furniture[key].append(e)
				assert(N.care(l,adult,b.id,N.HUG))
				var task=adult.tasks.front()
				var route=task.outing
				assert(not N.Outing.blocks(route,area,lot,nav.room.inverse()))
				assert(route.length>original.length and route.path[0].is_equal_approx(nav.room*b.nursery_at))
				assert(is_equal_approx(route.path[-1].distance_to(task.walk[-1]),.6))
				assert(task.walk[-1].is_equal_approx(nav.room*Vector3(1.7,.18,-2.)))
				adult.tasks.clear()
				l.s.furniture[key].clear()
				detours+=1
	assert(lots>=6 and directions.size()==2 and detours==lots*4)
	print("HUG_DETOURS_OK ",detours," LOTS ",lots," FACINGS ",directions.size())
	quit()
