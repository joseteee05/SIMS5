extends Node3D
const Studio=preload("studio.gd")
const Atlas=preload("atlas.gd")
const C="fff4da"
const INK="283b4c"
const BRICK="b55839"
var shells=[]
var interiors={}
var world=0
var cars=[]
var lamps=[]
var water
var season=0
var sea=false
var open_lot=-1

func paint(w,season_id=0):
	world=w
	season=season_id
	sea=w in [1,5]
	var d=Studio.new(self,w*1771+345)
	var lawn=["96c75f","eacb8c","82ac80","90c87b","77a36c","efd290"][w]
	if season==3 and not sea: lawn="dfe8ef"
	d.b(0,-0.51,0,96,0.96,80,lawn)
	for row in [-36,-18,0,18,36]:
		d.b(0,0.006,row,96,0.03,5.6,"566071")
		for x in range(-46,47,4):
			d.b(x,0.025,row,1.8,0.01,0.075,C)
		for sg in [-1,1]:
			d.b(0,0.025,row+sg*3.1,96,0.13,0.68,"e5dcc9")
			d.b(0,0.055,row+sg*2.85,96,0.1,0.19,"ffefda")
			d.b(0,0.025,row+sg*2.5,96,0.015,0.06,"fdd680")
	for x in range(-45,46,18):
		d.b(x,0.018,0,5.1,0.03,79,"566071")
		for z in range(-34,36,3):
			if absi(z)%18>3: d.b(x,0.042,z,0.07,0.01,1.35,C)
		for z in [-18,0,18]:
			d.b(x,0.04,z,5.5,0.015,7.2,"566071")
			for u in [-3.35,3.35]:
				for j in 8: d.b(x+u,0.048,z+j*0.57-2,1.24,0.012,0.28,"fff2de")
	for i in 20:
		var facing=Atlas.face(i)
		d.origin=Transform3D(Basis(Vector3.UP,PI if facing<0 else 0),Atlas.center(i))
		var type=Atlas.kind(w,i)
		d.b(0,0.015,0,12.85,0.13,11.55,"d9cebb")
		d.b(0,0.083,-0.35,12.16,0.036,9.24,lawn if type!="food" else "e5b68f")
		for a in [-1,1]:
			for j in 9:
				d.b(a*(0.68+j*0.662),0.097,5.0,0.64,0.05,1.73,"ede1c8" if j%2 else "f4e5cf")
			d.b(a*5.45,0.13,-0.12,0.69,0.1,8.5,"798f51")
			for j in 9:
				d.o(a*5.45,0.43,j-4,1.04,0.91,1.5,d.choose(["488853","70ae4e","68a457"]))
			var style=3 if sea else (2 if w==4 else (4 if season==2 else (1 if (i+a)%4==0 else 0)))
			d.tree(a*5.04,2.4 if type=="home" else -2.35,d.rnd(4.4,6.1),style)
			d.flowers(a*4.55,0.36,3.83,1.85,d.choose(["ffb53e","ec546e","ce94fb"]))
		for j in 5: d.b(0,0.12,2.4+j*0.74,2.0,0.08,0.69,"f4e5cf")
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
			var auto_node=Node3D.new()
			add_child(auto_node)
			var model=Studio.new(auto_node)
			car(model,d.choose(["eb6c4a","3c93c7","ffcd5b","f2e7ca","599e8b"]))
			model.flush()
			auto_node.position=Vector3(5*i-24,0.05,Atlas.center(i).z+facing*9+facing*1.35)
			auto_node.rotation.y=0 if facing==1 else PI
			cars.append([auto_node,facing*(2.5+0.12*i)])
	d.origin=Transform3D.IDENTITY
	for j in 165:
		var a=j*2.4
		var distance=d.rnd(51,85)
		var x=cos(a)*distance*1.26
		var z=sin(a)*distance
		if sea and z>0: continue
		var h=d.rnd(5,13)*(2.55 if w==4 else 1.0)
		d.o(x,-2,z,32,h*1.5,29,d.choose(["73a769","82b469","5e9364","8cba78"]) if w!=4 else d.choose(["899c9e","91a8af","d5e0e1"]))
		if j%2: d.tree(x*0.77,z*0.8,d.rnd(5,10),2 if w==4 else 0)
	d.flush()
	ocean()
func lamp(d,x,z):
	d.pole(x,1.52,z,0.087,3.04,INK)
	d.pole(x,0.36,z,0.21,0.64,INK,"taper")
	d.pole(x,3.06,z,0.39,0.1,INK)
	d.put("lit",Vector3(x,3.33,z),Vector3(0.27,0.48,0.27),"fff4bd")
	d.pole(x,3.68,z,0.56,0.23,INK,"cone")
	lamps.append(d.origin*Vector3(x,3.28,z))
func car(d,c):
	d.b(0,0.58,0,3.43,0.57,1.52,c)
	d.b(0,0.4,0,3.6,0.18,1.56,INK)
	d.b(-0.15,1.05,0,2.12,0.59,1.4,c)
	d.b(-0.14,1.07,0,2.26,0.49,1.33,"355263")
	d.b(-0.17,1.38,0,2.06,0.13,1.45,c)
	for side in [-1,1]:
		for x in [-0.69,0.34]:
			d.b(x,1.09,side*0.705,0.87,0.43,0.025,"486b82")
			d.b(x-0.27,0.71,side*0.775,0.2,0.048,0.04,INK)
		for x in [-1.12,1.12]:
			d.put("pipe",Vector3(x,0.34,side*0.74),Vector3(0.68,0.19,0.68),"28303a",Vector3(PI/2,0,0))
			d.put("pipe",Vector3(x,0.34,side*0.85),Vector3(0.36,0.028,0.36),"bbc5ca",Vector3(PI/2,0,0))
		d.b(1.72,0.65,side*0.48,0.06,0.22,0.4,C)
		d.b(-1.72,0.65,side*0.48,0.06,0.22,0.4,"db4343")
func window(d,x,y,z,width,height,shutter=false):
	d.b(x,y,z,width+0.23,height+0.24,0.15,C)
	d.put("glass",Vector3(x,y,z+0.085),Vector3(width,height,0.064),d.choose(["396279","54798b","467791","518c9c"]))
	d.b(x,y,z+0.15,0.054,height,0.06,C)
	d.b(x,y+height*0.15,z+0.15,width,0.05,0.06,C)
	d.b(x,y-height*0.5-0.1,z+0.04,width+0.43,0.13,0.34,"ffebc9")
	if shutter:
		for a in [-1,1]:
			d.b(x+a*(width*0.5+0.3),y,z+0.02,0.35,height+0.18,0.16,"35645e")
			for j in 9: d.b(x+a*(width*0.5+0.3),y-0.55+j*0.135,z+0.115,0.31,0.065,0.035,"488174")
func building(d,i,type):
	var shop=type!="home"
	var wall=d.choose([["ffe0a6","fac4a9","a7d2c8","ffd896","f5e4d1"],["ffe9c9","ffeee4","fdb284"],["849cb5","9abccc","6496a9"],["bd7352","d69366","eaa778"],["c88e54","bc7848"],["fff6e3","92dacc","f5bf73"]][world])
	var roof=d.choose(["50627b","486979","914939","aa543e"]) if not sea else "d1643a"
	var trim=d.choose(["15736e","cf5141","2d7084","cb7639"]) if shop else roof
	if i==7 and world==0: trim="c34936"
	var floors=1+i%2 if not shop else 2
	if world==2: floors=3+i%6
	if world==4: floors=1
	var top=0.16+floors*3.06
	for f in floors:
		var y=0.16+3.06*f
		d.b(0,y+1.53,-1.05,8.5,3.06,6.65,wall)
		d.b(0,y+0.14,-1.05,8.67,0.3,6.81,"e6d3b6" if f==0 else C)
		for s in [-1,1]:
			d.b(s*4.18,y+1.55,2.23,0.25,2.95,0.23,C)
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
					d.b(pos,y+0.71,2.57,1.72,0.32,0.49,BRICK)
					d.flowers(pos,y+0.91,2.58,1.52,"fd6871")
	if world==2 or sea:
		d.b(0,top,-1.05,8.99,0.29,7.04,C)
		for s in [-1,1]: d.b(0,top+0.31,-1.05+s*3.25,8.55,0.45,0.16,wall)
		d.b(-1.45,top+0.55,-0.51,3.4,1.1,2.5,wall)
		d.b(-1.45,top+1.15,-0.51,3.6,0.18,2.7,C)
	else:
		var pitch=0.52 if world!=4 else 0.79
		if season==3: roof="e9edf7"
		d.b(0,top,-1.05,9.12,0.27,7.48,C)
		for j in 14:
			var span=7.15*(1.0-j/14.0)
			d.b(0,top+(j+0.5)*0.252*tan(pitch),-1.05,8.46,0.28*tan(pitch),span,wall)
		for s in [-1,1]:
			d.b(0,top+tan(pitch)*1.84,-1.05+s*1.9,9.25,0.24,3.86/cos(pitch),roof,Vector3(s*pitch,0,0))
			for j in 11:
				d.b(0,top+0.1+tan(pitch)*0.348*j,-1.05+s*(3.82-0.348*j),9.35,0.085,0.17,Color(roof).darkened(0.12))
		d.b(0,top+tan(pitch)*3.76,-1.05,9.49,0.25,0.3,roof)
		d.b(2.85,top+1.63,-2.67,0.76,2.57,0.76,BRICK)
		d.b(2.85,top+2.96,-2.67,0.94,0.21,0.94,C)
	d.b(0,1.34,2.33,1.68,2.41,0.2,C)
	d.b(0,1.33,2.46,1.43,2.32,0.12,trim)
	d.b(0,1.69,2.55,1.11,1.31,0.09,"355970")
	d.o(0.58,1.22,2.63,0.12,0.13,0.14,"f9c26a")
	for u in [-2.57,2.57]:
		window(d,u,1.54,2.32,2.57 if shop else 1.72,1.93 if shop else 1.49,not shop)
	if shop:
		d.b(0,3.07,2.53,7.99,0.74,0.3,trim)
		d.signboard(Atlas.SITES[world][i],Vector3(0,3.08,2.7),7.2)
		for j in 19:
			var col=C if j%2 else trim
			d.b((j-9)*0.442,2.57,2.97,0.445,0.122,1.37,col,Vector3(0.29,0,0))
			d.b((j-9)*0.442,2.29,3.6,0.44,0.21,0.072,col)
			d.o((j-9)*0.442,2.2,3.6,0.44,0.23,0.076,col)
		for u in [-2.65,2.65]:
			if type=="food": d.umbrella(u,4.32,trim)
			else: d.bench(u,3.41)
	else:
		d.b(0,2.89,3.05,3.37,0.22,1.82,roof,Vector3(0.13,0,0))
		for u in [-1.39,1.39]:
			d.b(u,1.49,3.72,0.17,2.73,0.17,C)
			d.b(u,0.48,3.72,0.41,0.8,0.41,BRICK)
			d.flowers(u*1.92,0.45,2.83,1.76,"ffbb48")
			for j in 11: d.b(u*(1.14+j*0.257),0.58,4.48,0.184,0.94,0.1,C)
			for y in [0.39,0.79]: d.b(u*2.43,y,4.43,3.8,0.09,0.08,C)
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
	water=MeshInstance3D.new()
	water.mesh=PlaneMesh.new()
	water.mesh.size=Vector2(660,660)
	water.position.y=-0.42
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://art/tide.gdshader")
	water.material_override=mat
	add_child(water)
func motion(delta):
	for vehicle in cars:
		vehicle[0].position.x=wrapf(vehicle[0].position.x+delta*vehicle[1],-46,46)
