extends RefCounted

# A planned return never replaces the player's queue or changes the due date.
const WINDOW=120
const WAIT="Esperar el nacimiento"
const HOLD="Recibir en brazos"
const PLAN="Planificar la vuelta a casa"
const CANCEL="Cancelar la vuelta prevista"
const DURATION=24

static func waiting(p):
	return p.tasks and p.tasks.front().has("birth_due")

static func ready(p):
	return waiting(p) and not p.tasks.front().path and p.tasks.front().approach==0

static func eligible(p):
	return p.age==0 and p.get("days_old",0)<3 and not p.has("first_arms")

static func toggle(sim):
	var p=sim.player()
	var plan=sim.s.get("expected",{}).get(p.family,{})
	if not plan or p.id!=plan.parents.front() or not p.alive or waiting(p): return false
	plan.return_home=not plan.get("return_home",false)
	if plan.return_home and plan.due-sim.s.time<=WINDOW: return_home(sim,plan)
	return true

static func return_home(sim,plan):
	var p=sim.s.people[plan.parents.front()]
	var home=sim.s.homes[plan.family]
	if not p.alive or p.family!=home.id or p.tasks or p.world!=home.world: return
	var target=home.lot
	var nav=sim.Use.navigation(sim,p,target)
	var at=nav.room*(plan.spot+Vector3(0,0,-.6))
	var points=nav.route(sim.Use.start_cell(nav,p,target),nav.cell(at))
	if not points:
		plan.return_home=false
		if p.id==sim.s.active: sim.tell("No hay paso hasta la cuna. Revisa los muebles y vuelve a intentarlo.")
		return
	if not sim.queue(p,WAIT,sim.Atlas.doorstep(target),plan.due-sim.s.time+1): return
	var task=p.tasks.front()
	sim.Use.Walk.assign(task,points,target)
	task.birth_due=plan.due
	task.facing=PI if sim.Atlas.face(target)<0 else 0.
	task.reveal=true
	# Once queued, ordinary cancellation must not schedule a second trip.
	plan.return_home=false

static func tick(sim,plan,remaining):
	var p=sim.s.people[plan.parents.front()]
	if remaining==WINDOW and sim.player().family==plan.family:
		sim.tell("Faltan dos horas para que llegue "+plan.name+" · Hogar → Crianza")
	if plan.get("return_home",false): return_home(sim,plan)
	if waiting(p): p.tasks.front().left=remaining+1

static func arrive(sim,plan,child):
	var p=sim.s.people[plan.parents.front()]
	if not waiting(p): return
	var task=p.tasks.front()
	if task.birth_due!=plan.due: return
	if not p.alive or p.family!=child.family or p.world!=child.world or task.walk_lot!=sim.Nursery.lot(sim,p):
		p.tasks.pop_front()
		return
	# Keep the path on late arrivals. Only someone already beside the cot
	# starts the scene holding the baby. Others first walk over and lift it.
	task.at_birth=ready(p)
	task.erase("birth_due")
	task.verb=HOLD
	task.care_child=child.id
	task.left=DURATION
	task.reveal=true

static func welcome(sim,p,child):
	child.first_arms=p.id
	child.tucked_until=sim.s.time+60
	child.sleep_until=child.tucked_until
	sim.soothe(child,5,45)
	sim.soothe(p,4,22)
	sim.emotion(p,"Felicidad",18)
	sim.emotion(child,"Felicidad",6)
	sim.Family.bond(p,child,mini(100,p.links.get(child.id,0)+7))
	sim.memory(p,"Recibí en brazos a "+child.name+" por primera vez")
	sim.memory(child,p.name+" me dio la bienvenida en brazos")
