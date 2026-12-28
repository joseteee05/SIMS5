extends Node3D
const Vehicle=preload("vehicle.gd")
const Studio=preload("studio.gd")
const Atlas=preload("atlas.gd")
const C="fff4da"
const INK="283b4c"
const BRICK="b55839"
var shells=[]
var sight_boxes=[]
var camera_trees=[]
var obscured=[]
var hidden_cars=[]
var interiors={}
var world=0
const Taxi=preload("taxi.gd")
var cars=[]
var service_car
var previous_metres=0.
var traffic=1.
var lamps=[]
var lighting=preload("street_lighting.gd").new()
var water
var season=0
var sea=false
var terrain
const Hills=preload("hills.gd")
var open_lot=-1

func paint(w,season_id=0):
	world=w
	season=season_id
	sea=w in [1,5]
	terrain=Hills.new()
	terrain.init(w,season_id)
	terrain.layers=2
	add_child(terrain)
	var d=Studio.new(self,w*1771+345)
	d.put("grass",Vector3(0,-0.51,-70),Vector3(380,0.96,220 if sea else 380),"aeff92")
	if sea: promenade(d)
	if w==4:
		for j in 22:
			var a=j*TAU/22
			d.prop("mountainside",Vector3(72*sin(a),-2,66*cos(a)),PI+a,d.rnd(2.0,4.81),185)
	for row in [-36,-18,0,18,36]:
		d.put("asphalt",Vector3(0,0.006,row),Vector3(96,0.03,5.6),"e0e5f1")
		for x in range(-46,47,4):
			d.put("stripe",Vector3(x,.025,row),Vector3(1.8,.01,.075),C)
		for sg in [-1,1]:
			d.put("stone",Vector3(0,0.025,row+sg*3.1),Vector3(96,0.13,0.68),"c1bbb2")
			d.put("stone",Vector3(0,0.055,row+sg*2.85),Vector3(96,0.1,0.19),"f6f0ed")
			d.put("stripe",Vector3(0,.025,row+sg*2.5),Vector3(96,.015,.06),"fdd680")
	for x in range(-45,46,18):
		d.put("asphalt",Vector3(x,0.018,0),Vector3(5.1,0.03,79),"dde2eb")
		for z in range(-34,36,3):
			if absi(z)%18>3: d.put("stripe",Vector3(x,.042,z),Vector3(.07,.01,1.35),C)
		for z in [-18,0,18]:
			d.put("asphalt",Vector3(x,0.04,z),Vector3(5.5,0.015,7.2),"dce1e8")
			for u in [-3.35,3.35]:
				for j in 8: d.put("stripe",Vector3(x+u,.048,z+j*.57-2),Vector3(1.24,.012,.28),"fff2de")
	for i in 20:
		var facing=Atlas.face(i)
		d.origin=Transform3D(Basis(Vector3.UP,PI if facing<0 else 0),Atlas.center(i))
		var type=Atlas.kind(w,i)
		d.put("stone",Vector3(0,0.015,0),Vector3(12.85,0.15,11.55),"ffffff")
		if type not in ["food","work","music"]:
			d.put("sand" if sea else "grass",Vector3(0,0.083,-0.35),Vector3(12.16,0.036,9.24),"fcf5e6" if sea else "b6ff89")
		for a in [-1,1]:
			d.put("grass",Vector3(a*5.45,0.13,-0.12),Vector3(0.72,0.11,8.5),"a3d085")
			for j in [-2.4,1.41]:
				d.prop("shrub_02",Vector3(a*5.34,0.12,j),PI*0.5,0.92,35)
			d.tree(a*5.24,2.4 if type=="home" else -2.35,d.rnd(5.8,8.3))
			if type=="food":
				d.prop("planter_box_03",Vector3(a*4.77,0.1,3.8),0,1.05,35)
				d.flowers(a*4.77,1.03,3.8,1.05,"d31212")
			d.flowers(a*4.55,0.19,4.52,1.85,"ffab58")
		if type!="food": d.put("stone",Vector3(0,0.116,3.96),Vector3(2.04,0.051,3.56),"f2ede1")
		lamp(d,-5.76,5.3)
		var n=Node3D.new()
		shells.append(n)
		add_child(n)
		var e=Studio.new(n,235+i+77*w)
		e.origin=d.origin
		if type=="garden": garden(e,i)
		else: building(e,i,type)
		e.flush()
		if i%2==1:
			var color=d.choose(["eb6c4a","3c93c7","ffcd5b","f2e7ca","599e8b"])
			var auto_node=car(i in [3,7],color)
			auto_node.position=Vector3(wrapf(11*i+5,-44,44),0.05,Atlas.center(i).z+facing*9+facing*1.35)
			auto_node.rotation.y=0 if facing==1 else PI
			cars.append([auto_node,facing*(2.5+0.12*i)])
	d.origin=Transform3D.IDENTITY
	for j in 51:
		var a=j*2.4
		var distance=d.rnd(48,64)
		var x=cos(a)*distance*1.23
		var z=sin(a)*distance
		if sea and z>35: continue
		d.tree(x,z,d.rnd(9,17))
	if sea: headlands(d)
	if w==2: skyline(d)
	d.flush()
	ocean()
	for obj in get_children():
		if obj.has_meta("canopy"): camera_trees.append(obj)
func skyline(d):
	# Two rings of scenery beyond the accessible streets.
	for ring in 2:
		var radius=63+ring*34
		for side in 4:
			d.origin=Transform3D(Basis(Vector3.UP,side*PI/2),Vector3.ZERO)
			for j in range(-4-ring,5+ring):
				var x=j*(13.5+ring*4.4)+d.rnd(-1.5,1.5)
				var z=radius+d.rnd(-4.,5.9)
				var width=d.rnd(10.,15.4)
				var height=d.rng.randi_range(3+ring*2,8+ring*9)*3.06
				var tint=d.choose(["767675","ccbfa9","98969a","444c57","8f7060"])
				d.put("tower",Vector3(x,height*.5-.3,z),Vector3(width,height,12),C)
				d.b(x,height-.24,z,width+.25,.38,12.25,tint)
				d.b(x,height+.54,z,width*.72,1.81,7.8,tint)
				for s in [-1,1]:
					d.b(x+s*(width*.5-.21),height*.5,z-6.02,.42,height,.39,tint)
				if ring and j%2:
					d.put("tower",Vector3(x,height+3.06,z),Vector3(width*.79,6.12,9.3),C)
					d.pole(x,height+8,z,.097,6,"69696c")
	d.origin=Transform3D.IDENTITY
func headlands(d):
	# A broken silhouette behind the boardwalk, dropping into the sea.
	for signum in [-1,1]:
		for i in 12:
			var bank=Vector3(signum*(59.0+sin(i*0.68)*3.1+i*0.59),0,17+i*4.45)
			var scale=d.rnd(1.48,2.46)
			var peak=10.4+3.1*cos(i*.75)-maxf(i-6,0)*2.1
			var foot=bank+Vector3.UP*(peak-scale*10.2)
			d.prop("mountainside",foot,-signum*1.61+d.rnd(-0.4,0.4),scale,201)
			if i<8:
				d.prop("island_tree_01",bank+Vector3(-signum*4.6,-.15,0),d.rnd(-PI,PI),d.rnd(1.43,2.38),162)
				d.prop("shrub_02",Vector3(signum*d.rnd(48,50),-.12,bank.z),signum*1.57,1.67,129)
		for i in 8:
			var size=d.rnd(1.45,3.8)
			var h=(1.-absf(i-3.5)*.24)*d.rnd(9.8,16.)
			d.prop("mountainside",Vector3(signum*(88+i*9),h-10.15*size,133+d.rnd(-5,5)),PI+d.rnd(-.3,.3),size,325)
func lamp(d,x,z):
	lighting.lamp(d.prop("street_lamp_01",Vector3(x,0.09,z),0,1.0))
	lamps.append(d.origin*Vector3(x,3.28,z))
func car(taxi,color="ffc329"):
	var auto=Vehicle.new()
	add_child(auto)
	auto.build(lighting,"ffb510" if taxi else color,taxi)
	return auto
func window(d,x,y,z,width,height,shutter=false):
	var frame="333535"
	d.put("plaster",Vector3(x,y,z),Vector3(width+0.28,height+0.29,0.154),"dfd5ba")
	d.b(x,y,z+0.07,width+0.11,height+0.1,0.08,frame)
	d.put("glass",Vector3(x,y,z+0.113),Vector3(width,height,0.022),"a7b5b7")
	d.b(x,y,z+0.149,0.042,height,0.062,frame)
	d.b(x,y+height*0.22,z+0.149,width,0.046,0.065,frame)
	for side in [-1,1]:
		d.b(x+side*width*0.49,y,z+0.154,0.04,height+0.059,0.06,frame)
		d.b(x,y+side*height*0.5,z+0.154,width,0.04,0.062,frame)
	d.put("plaster",Vector3(x,y-height*0.5-0.115,z+0.082),Vector3(width+0.44,0.123,0.33),"beb6a5")
	d.b(x,y+height*0.5+0.15,z+0.065,width+0.35,0.073,0.226,"ccbda7")
	if shutter:
		for a in [-1,1]:
			d.b(x+a*(width*0.5+0.3),y,z+0.02,0.35,height+0.18,0.16,"23423e")
			for j in 26: d.b(x+a*(width*0.5+0.3),y-0.745+j*0.06,z+0.115,0.31,0.055,0.035,"34544a",Vector3(-0.48,0,0))
func building(d,i,type):
	var shop=type!="home"
	var wall=d.choose([["ffe0a6","fac4a9","a7d2c8","ffd896","f5e4d1"],["ffe9c9","ffeee4","fdb284"],["849cb5","9abccc","6496a9"],["bd7352","d69366","eaa778"],["c88e54","bc7848"],["fff6e3","92dacc","f5bf73"]][world])
	var roof=d.choose(["50627b","486979","914939","aa543e"]) if not sea else "d1643a"
	var trim=d.choose(["15736e","cf5141","2d7084","cb7639"]) if shop else roof
	if i==7 and world==0: trim="653729"
	var floors=1+i%2 if not shop else 2
	if world==2: floors=3+i%6
	if world==4: floors=1
	var top=0.16+floors*3.06+(.54 if world==4 and shop else .0)
	var center=Atlas.center(i)+Vector3(0,0,-1.05*Atlas.face(i))
	sight_boxes.append(AABB(center-Vector3(4.54,.1,3.54),Vector3(9.08,top+1.85,7.08)))
	# Keep the blocker inside the solid walls. It hides with the shell on entering a lot.
	var blocker=OccluderInstance3D.new()
	blocker.name="Walls"
	var volume=BoxOccluder3D.new()
	volume.size=Vector3(8.36,3.06*floors-.16,6.51)
	blocker.occluder=volume
	blocker.position=center+Vector3.UP*(.16+1.53*floors)
	d.parent.add_child(blocker)
	for f in floors:
		var y=0.16+3.06*f
		d.put("tower" if world==2 and f>0 else ("brick" if (shop and not sea) or i%3==0 else "plaster"),Vector3(0,y+1.53,-1.05),Vector3(8.5,3.06,6.65),"fff9ef" if shop else Color(wall).lerp(Color.WHITE,0.53))
		for g in [-1,1]:
			d.pole(g*4.09,y+1.5,2.41,0.083,3.09,"403832")
			for r in [0.2,2.6]: d.pole(g*4.09,y+r,2.41,0.097,0.064,INK)
		d.b(0,y+0.107,-1.05,8.67,0.19,6.81,"5e5546" if f==0 else "cfbeab")
		for s in [-1,1]:
			d.b(s*4.18,y+1.55,2.23,0.13,3.06,0.18,"a09382")
		if world==2 and f>0:
			var casing=["444748","85766a","494f5a","a3a2a3","dfd1af"][i%5]
			for side in [-1,1]:
				for u in [-1,1]:
					d.b(u*4.24,y+1.53,-1.05+side*3.31,.22,3.06,.22,casing)
					if i%3==0: d.b(u*2.16,y+1.53,-1.05+side*3.36,.14,3.06,.19,casing)
			continue
		for side in [-1,1]:
			var tr=d.origin
			d.origin=tr*Transform3D(Basis(Vector3.UP,side*PI/2),Vector3(side*4.25,0,-1.05))
			for j in [-1.72,1.72]: window(d,j,y+1.6,0,1.3,1.49)
			d.origin=tr
		d.origin=d.origin*Transform3D(Basis(Vector3.UP,PI),Vector3(0,0,-2.1))
		for pos in [-2.5,0,2.5]: window(d,pos,y+1.6,2.29,1.44,1.57)
		d.origin=d.origin*Transform3D(Basis(Vector3.UP,PI),Vector3(0,0,-2.1))
		if f>0:
			for pos in [-2.66,0,2.66]:
				window(d,pos,y+1.56,2.29,1.55,1.5,world!=2)
				if f==1:
					d.put("oak",Vector3(pos,y+0.63,2.57),Vector3(1.72,0.24,0.41),"d3d5ca")
					d.flowers(pos,y+0.838,2.58,1.52,"fd6871")
	if world==2 or sea:
		d.b(0,top,-1.05,8.99,0.29,7.04,C)
		for s in [-1,1]: d.b(0,top+0.31,-1.05+s*3.25,8.55,0.45,0.16,wall)
		d.b(-1.45,top+0.55,-0.51,3.4,1.1,2.5,wall)
		d.b(-1.45,top+1.15,-0.51,3.6,0.18,2.7,C)
	else:
		var pitch=0.52 if world!=4 else 0.79
		if world==4 and shop: d.put("oak",Vector3(0,top-.36,-1.05),Vector3(8.52,.62,6.69),"967563")
		d.b(0,top,-1.05,9.12,0.27,7.48,C)
		for j in 14:
			var span=7.15*(1.0-j/14.0)
			d.b(0,top+(j+0.5)*0.252*tan(pitch),-1.05,8.46,0.28*tan(pitch),span,wall)
		for s in [-1,1]:
			d.put("slate" if i%2 else "tile",Vector3(0,top+tan(pitch)*1.84,-1.05+s*1.9),Vector3(9.25,0.19,3.86/cos(pitch)),"818e9e" if i%2 else "ffffff",Vector3(s*pitch,0,0))
			d.b(0,top+0.02,-1.05+s*3.79,9.27,0.129,0.119,"42413f")
			for j in 21:
				d.b(j*0.445-4.45,top-0.139,-1.05+s*3.47,0.079,0.135,0.55,"756451")
		d.b(0,top+tan(pitch)*3.76,-1.05,9.32,0.17,0.25,"54463d")
		d.put("brick",Vector3(2.85,top+1.63,-2.67),Vector3(0.76,2.57,0.76),"fff4dd")
		d.b(2.85,top+2.96,-2.67,0.94,0.21,0.94,C)
	d.b(0,1.34,2.33,1.68,2.41,0.2,C)
	d.put("oak",Vector3(0,1.33,2.46),Vector3(1.43,2.32,0.12),"9e9681")
	d.put("glass",Vector3(0,1.55,2.55),Vector3(1.15,1.5,0.06),"c6c7bc")
	d.o(0.58,1.22,2.63,0.12,0.13,0.14,"f9c26a")
	for u in [-2.57,2.57]:
		window(d,u,1.54,2.32,2.57 if shop else 1.72,1.93 if shop else 1.49,not shop)
	if shop:
		d.put("oak",Vector3(0,3.07,2.53),Vector3(7.99,0.74,0.3),"745956")
		for u in [-1,1]: d.b(0,3.07+u*0.344,2.68,8.02,0.017,0.027,"c09d5d")
		d.signboard(Atlas.SITES[world][i],Vector3(0,3.08,2.72),6.8)
		for edge in [-1,1]:
			d.b(edge*2.51,3.06,2.692,1.26,0.016,0.02,"cbae73")
			d.pole(edge*3.51,3.54,2.95,0.42,0.25,"342e2b","cap")
			d.b(edge*3.51,3.68,2.64,0.035,0.05,0.67,"342e2b")
		for j in 19:
			var col="ddd0b6" if j%2 else "862d20"
			d.b((j-9)*0.442,2.57,2.97,0.445,0.122,1.37,col,Vector3(0.29,0,0))
			d.b((j-9)*0.442,2.29,3.6,0.44,0.21,0.072,col)
			d.o((j-9)*0.442,2.2,3.6,0.44,0.23,0.076,col)
		for u in [-2.65,2.65]:
			if type=="food":
				d.umbrella(u,4.2,"e4c59d")
				d.put("oak",Vector3(u,.57,2.584),Vector3(2.23,.23,.33),"946449")
				for h in [.49,.65]: d.b(u,h,2.756,2.26,.024,.021,"492e23")
				for span in [-.71,0.,.71]:
					d.prop("periwinkle_plant",Vector3(u+span,.643,2.62),span*4.,.54,24)
					d.prop("flower_gazania",Vector3(u+span+.08,.66,2.62),1.-span,.46,22)
			else: d.bench(u,3.41)
	else:
		d.b(0,2.89,3.05,3.37,0.22,1.82,roof,Vector3(0.13,0,0))
		for u in [-1.39,1.39]:
			d.put("oak",Vector3(u,1.49,3.72),Vector3(.17,2.73,.17),"ebe7dd")
			d.put("brick",Vector3(u,.48,3.72),Vector3(.41,.8,.41),"e5c4aa")
			d.put("plaster",Vector3(u,.9,3.72),Vector3(.46,.065,.46),"cbbfa9")
			d.flowers(u*1.92,0.45,2.83,1.76,"ffbb48")
			for j in 11:
				var x=u*(1.14+j*.257)
				d.put("oak",Vector3(x,.58,4.48),Vector3(.184,.94,.10),"dbcdb3")
				d.put("oak",Vector3(x,1.065,4.48),Vector3(.20,.044,.118),"e9dec6")
			for y in [0.39,0.79]: d.b(u*2.43,y,4.43,3.8,0.09,0.08,C)
			if world==0 and i==6:
				d.put("oak",Vector3(u*2.08,.72,4.58),Vector3(1.46,.21,.23),"88553a")
				d.put("oak",Vector3(u*2.08,.835,4.58),Vector3(1.49,.044,.256),"bc7548")
				d.flowers(u*2.08,.86,4.58,1.39,"e66f67" if u>0 else "ffbf67")
				for k in 4:
					d.b(u*2.08-.55+.36*k,.725,4.708,.042,.25,.034,"483831")
		if world==0 and i==6:
			d.b(.0,2.82,2.51,1.44,.32,.045,"214443")
			d.signboard("Casa Abril",Vector3(0,2.82,2.54),1.32)
			for side in [-1,1]:
				d.pole(side*1.12,2.21,2.58,.18,.27,"49352b","cap")
				d.o(side*1.12,2.01,2.57,.14,.22,.14,"ffdaa0")
func garden(d,i):
	var title=Atlas.SITES[world][i]
	d.b(0,0.129,0,10,0.03,1.45,C)
	d.b(0,0.128,0,1.6,0.03,9.2,C)
	if "Playa" in title or title=="Camping":
		for x in [-3,0,3]: d.umbrella(x,-1,d.choose(["fda44b","2cbfae","ef6551"]))
	elif title=="Piscina":
		d.b(0,0.18,0,8,0.16,5.5,C)
		d.b(0,0.28,0,7.6,0.06,5.11,"4ccee5")
	else:
		d.pole(0,0.28,0,4.2,0.35,C,"disc")
		d.pole(0,0.47,0,3.8,0.07,"50c9d2","disc")
		d.pole(0,1.27,0,0.38,1.6,C,"taper")
		d.pole(0,1.48,0,1.93,0.43,C,"pot")
		d.pole(0,1.7,0,2.24,0.05,"78ddec","disc")
		d.o(0,2,0,0.47,0.66,0.47,C)
		for j in 19: d.pole(cos(j)*1.09,1.05,sin(j)*1.09,0.048,1.26,"a5f2fb")
	for a in [-3.3,3.3]:
		d.bench(a,2.87)
		d.tree(a,-3.15,5.9,3 if sea else (2 if world==4 else 1))
func ocean():
	if not sea: return
	water=MeshInstance3D.new()
	water.layers=2
	water.mesh=PlaneMesh.new()
	water.mesh.size=Vector2(660,660)
	water.mesh.subdivide_width=440
	water.mesh.subdivide_depth=48
	water.position.y=-0.42
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://art/tide.gdshader")
	water.material_override=mat
	add_child(water)
func service(trip,blend):
	if not trip or trip.phase==Taxi.EXIT:
		if service_car:
			service_car.queue_free()
			service_car=null
		previous_metres=0.
		return
	var metres=lerpf(trip.previous,trip.distance,blend)
	if not service_car:
		service_car=car(true)
		previous_metres=metres
	var at=Taxi.sample(trip,metres)
	var heading=Taxi.sample(trip,metres+.92)-Taxi.sample(trip,metres-.92)
	service_car.position=at
	service_car.rotation.y=atan2(-heading.z,heading.x)
	service_car.roll(metres-previous_metres)
	previous_metres=metres

func motion(delta):
	for vehicle in cars:
		var auto=vehicle[0]
		var travel=delta*vehicle[1]*traffic
		var forward=signf(travel)
		# Keep a gap to stopped taxis, crossing traffic and slower vehicles.
		var gap=absf(travel)
		for other in cars:
			if other==vehicle or absf(other[0].position.z-auto.position.z)>1.: continue
			var ahead=wrapf((other[0].position.x-auto.position.x)*forward,0.,92.)
			gap=minf(gap,maxf(0.,ahead-5.3))
		if service_car:
			var offset=service_car.position-auto.position
			if absf(offset.z)<2.33:
				var ahead=offset.x*forward
				if ahead>=0.: gap=minf(gap,maxf(0.,ahead-5.3))
		auto.position.x=wrapf(auto.position.x+gap*forward,-46,46)
		auto.roll(gap)

func follow_distance(target,axis,desired):
	var length=desired
	for box in sight_boxes:
		var hit=box.intersects_segment(target,target+axis*length)
		if hit!=null: length=minf(length,maxf(.32,target.distance_to(hit)-.11))
	return length
func place_camera(eye,target,tracking):
	for car_node in hidden_cars:
		if is_instance_valid(car_node): car_node.show()
	hidden_cars.clear()
	# A tree between the camera and its subject must not mask the player's next step.
	if not tracking:
		for tree in obscured: tree.show()
		obscured.clear()
		return
	var between=eye-target
	var span=between.length_squared()
	if span<.01: return
	if target.y<2.8:
		for vehicle in cars:
			var body=vehicle[0]
			var box=AABB(body.position-Vector3(2.42,.0,.98),Vector3(4.84,1.63,1.96))
			if box.intersects_segment(target,eye)!=null:
				body.hide()
				hidden_cars.append(body)
	for tree in camera_trees:
		var trunk=tree.position
		var point=Vector3(trunk.x,clampf(target.y,.1,5.6*tree.scale.x),trunk.z)
		var u=(point-target).dot(between)/span
		var hide_tree=false
		if u>0. and u<1.38:
			var along=target+between*minf(u,1.)
			var margin=(.64 if along.y<2.1 else 1.84)*clampf(tree.scale.x*.72,.85,1.52)
			if tree in obscured: margin+=.34
			hide_tree=Vector2(along.x-trunk.x,along.z-trunk.z).length()<margin and along.y<tree.scale.x*5.6
		if hide_tree and tree.visible:
			tree.hide()
			obscured.append(tree)
		elif not hide_tree and tree in obscured:
			tree.show()
			obscured.erase(tree)
func trim_trees(i):
	place_camera(Vector3.ZERO,Vector3.ZERO,false)
	for child in get_children():
		if child.has_meta("canopy"):
			child.visible=i<0 or child.position.distance_to(Atlas.center(i))>9.2
func promenade(d):
	var shore=MeshInstance3D.new()
	shore.mesh=PlaneMesh.new()
	shore.mesh.size=Vector2(184,15)
	shore.mesh.subdivide_width=736
	shore.mesh.subdivide_depth=45
	shore.position=Vector3(0,-.035,46.1)
	shore.extra_cull_margin=2
	var beach=ShaderMaterial.new()
	beach.shader=preload("res://art/beach.gdshader")
	beach.set_shader_parameter("diffuse",preload("res://art/surfaces/sand_01_diff_1k.jpg"))
	beach.set_shader_parameter("detail",preload("res://art/surfaces/sand_01_nor_gl_1k.jpg"))
	shore.material_override=beach
	add_child(shore)
	for i in range(-6,7):
		var x=i*7.1
		d.prop("island_tree_01",Vector3(x,0,39.6),d.rnd(-PI,PI),1.25,79)
		d.umbrella(x+1.1,44,d.choose(["eee7d9","d5a467","ba7045","57808d"]))
		for a in [1,-1]:
			var px=x+1.1+a*1.21
			var angle=sin(px*14.15)*.19
			d.origin=Transform3D(Basis(Vector3.UP,angle),Vector3(px,0,sin(px)*.26+46.6))
			var fabric=d.choose(["f6e8cd","dce7dc","62979c","eae0ca"])
			d.put("linen",Vector3(0,0.19,0),Vector3(0.71,0.14,1.82),fabric)
			d.put("linen",Vector3(0,0.41,-.58),Vector3(0.71,0.11,0.78),fabric,Vector3(0.53,0,0))
			for z in [-.6,.6]: d.b(0,0.055,z,0.55,0.21,0.08,"704932")
			d.origin=Transform3D.IDENTITY
	for j in range(24):
		var x=-42+3.6*j
		d.b(x,0.21,38.78,0.16,0.48,0.16,"674b33")
		d.b(x,0.31,38.78,3.55,0.09,0.07,"826348")
	for j in 21:
		d.put("oak",Vector3(24,0.145,48+j*0.51),Vector3(3.35,0.18,0.506),"ffffec")
		if j%4==0:
			for a in [-1,1]: d.pole(24+a*1.56,0.0,48+j*0.51,0.23,1.29,"644e34")
