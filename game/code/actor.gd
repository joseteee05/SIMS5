extends Node3D
const Studio=preload("studio.gd")
const SKINS=["f7cfad","e4a178","b97552","824832","573129","f5b88b"]
const HAIR=["442939","251f27","804239","efa955","b94932","c7a290","22505a"]
const WEAR=["279b8d","d4504c","efaf3e","537cc2","af73b7","f5eedb","2e485a","e6814a"]
var arms=[]
var legs=[]
var torso
var head
var phase=0.0
var eyes
var mouth
var ring
var body_color
var person_id
func part(p,x,y,z):
	var node=Node3D.new()
	p.add_child(node)
	node.position=Vector3(x,y,z)
	return node
func dress(who):
	person_id=who.id
	phase=who.id*2.39
	var skin=SKINS[who.skin]
	var hair=HAIR[who.hair]
	var shirt=WEAR[who.shirt]
	var jeans=["2e4a6a","354858","72493d","e1b990"][who.id%4]
	var style=who.style
	var shoes="f4f3df"
	body_color=shirt
	scale=Vector3(who.width,who.height,who.width)*(0.58 if who.age<13 else 1.0)
	torso=part(self,0,0.87,0)
	var d=Studio.new(torso)
	d.pole(0,0.27,0,0.39,0.52,shirt,"pot")
	d.o(0,0.49,0,0.52,0.21,0.38,shirt)
	d.pole(0,0.57,0,0.18,0.22,skin)
	d.pole(0,0.56,0,0.26,0.07,"fff0dc")
	d.o(0,0.013,0,0.47,0.35,0.38,jeans)
	if style in [1,3]:
		d.pole(0,0,0,0.64,0.36,shirt,"taper")
		d.pole(0,0.14,0,0.455,0.059,"6a4330")
	else:
		d.pole(0,0.08,0,0.421,0.068,"623a2a")
		for i in 3: d.o(0,0.18+0.12*i,0.23,0.04,0.04,0.027,shoes)
	d.flush()
	head=part(torso,0,0.79,0)
	d=Studio.new(head)
	d.o(0,0.02,0,0.516,0.594,0.493,skin)
	d.o(0,-0.064,0.06,0.428,0.421,0.392,skin)
	d.o(0,-0.062,0.253,0.057,0.067,0.045,skin)
	d.o(0,0.175,-0.057,0.56,0.389,0.52,hair)
	d.o(0,0.053,-0.131,0.534,0.503,0.341,hair)
	for a in [-1,1]:
		d.o(0.238*a,-0.028,0,0.086,0.14,0.07,skin)
		d.o(0.104*a,0.074,0.234,0.099,0.024,0.021,hair)
		d.o(a*0.215,0.084,0.044,0.101,0.205,0.138,hair)
		if style in [1,3]:
			d.o(a*0.22,0.0,-0.09,0.157,0.64,0.32,hair)
			d.o(a*0.25,-0.091,0.04,0.035,0.062,0.034,"ffc568")
	if style==1:
		d.o(0,0.348,-0.13,0.307,0.275,0.32,hair)
	if style==2:
		for j in 10: d.o(0.18*cos(j),0.226+0.054*sin(j*3),0.168*sin(j),0.235,0.244,0.233,hair)
	if style==3: d.o(-0.02,-0.145,-0.175,0.5,0.66,0.29,hair)
	d.put("orb",Vector3(-0.074,0.203,0.151),Vector3(0.384,0.18,0.194),hair,Vector3(0,0,0.31))
	d.flush()
	eyes=part(head,0,0,0)
	d=Studio.new(eyes)
	for a in [-1,1]:
		d.o(a*0.102,0,0.226,0.081,0.092,0.036,"fff8e9")
		d.o(a*0.101,0,0.243,0.055,0.079,0.029,"272330")
		d.o(a*0.102+0.012,0.02,0.257,0.017,0.022,0.01,"ffffff")
	d.flush()
	mouth=part(head,0,-0.139,0.236)
	d=Studio.new(mouth)
	d.o(0,0,0,0.084,0.022,0.018,"853d3c")
	d.flush()
	for a in [-1,1]:
		var arm=part(torso,0.256*a,0.454,0)
		arm.rotation.z=0.11*a
		arms.append(arm)
		d=Studio.new(arm)
		d.o(0,-0.09,0,0.178,0.321,0.202,shirt)
		d.pole(0,-0.32,0,0.126,0.356,skin,"pot")
		d.o(0,-0.559,0.027,0.131,0.199,0.142,skin)
		d.flush()
		var leg=part(self,0.116*a,0.878,0)
		legs.append(leg)
		d=Studio.new(leg)
		d.pole(0,-0.249,0,0.184,0.529,jeans,"pot")
		d.o(0,-0.436,0,0.178,0.214,0.193,jeans)
		d.flush()
		var calf=part(leg,0,-0.44,0)
		d=Studio.new(calf)
		d.pole(0,-0.178,0,0.144,0.335,jeans,"pot")
		d.o(0,-0.372,0.045,0.184,0.147,0.315,shoes)
		d.b(0,-0.411,0.044,0.18,0.046,0.306,"533538")
		d.flush()
func animate(dt,walking,activity):
	phase+=dt*(8.1 if walking else 2.4)
	var wave=sin(phase)
	var dance=activity=="Bailar"
	var talk=activity in ["Conversar","Coquetear","Discutir"]
	var stride=0.47 if walking else (0.28 if dance else 0.02)
	for i in 2:
		var step=wave*(1 if i else -1)
		legs[i].rotation.x=step*stride
		legs[i].get_child(2).rotation.x=maxf(0,cos(phase)*(1 if i else -1))*stride*1.1
		arms[i].rotation.x=-step*stride-(1.4 if (dance or (talk and i==1)) else 0.0)
		arms[i].rotation.z=(1 if i else -1)*(0.11+(0.76+step*0.55 if dance else 0.0))
	torso.position.y=0.87+abs(wave)*stride*0.12+wave*0.009
	torso.rotation.y=wave*stride*0.39
	head.rotation.y=sin(phase*0.38)*0.22
	eyes.scale.y=0.1 if fmod(phase,9)>8.74 else 1.0
	mouth.scale.y=1.0+(1.0+sin(phase*5))*1.42 if talk else 1.0
