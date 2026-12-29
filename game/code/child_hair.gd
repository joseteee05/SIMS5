extends RefCounted

# A continuous scalp surface with curved ridges. The lower edge follows the
# nape, clears both ears and sweeps higher across the forehead.
const WIDTH=224
const ROWS=32
static var cached

static func strand(theta,t):
	var a=theta+.38*sin(PI*t*.94)+.108*cos(PI*t+theta*3.)*t
	var front=smoothstep(.15,.83,cos(a))
	var back=smoothstep(.18,.95,-cos(a))
	var lock=theta*19.+.87*sin(7.*theta)
	var ripple=.5+.5*cos(lock)
	var hairline=1.64-.55*front+.67*back+.08*sin(a*4.)+.055*ripple+.014*sin(3.*lock)
	var phi=hairline*t
	var wave=(.0033*ripple+.00084*cos(3.*lock)+.00032*sin(5.*lock))*sin(phi)
	var edge=.007*smoothstep(.86,1.,t)
	var width=.097+wave-edge
	return Vector3(sin(a)*sin(phi)*width,cos(phi)*(.12+wave-edge),cos(a)*sin(phi)*(width+.005)-.004)

static func mesh():
	if cached: return cached
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in ROWS+1:
		var t=float(row)/ROWS
		for i in WIDTH:
			var theta=TAU*i/WIDTH
			var lock=theta*19.+.87*sin(7.*theta)
			var tint=.73+.11*cos(lock)+.054*sin(lock*3.)+.064*cos(theta*104.)
			var value=lerpf(.43,tint,smoothstep(.0,.32,t))*(1.-.39*smoothstep(.77,1.,t))
			var strand_dir=strand(theta,t+.005)-strand(theta,t-.005)
			var cross_dir=strand(theta+.004,t)-strand(theta-.004,t)
			var normal=strand_dir.cross(cross_dir).normalized() if row else Vector3.UP
			st.set_normal(normal)
			st.set_color(Color(value,value,.96*value))
			st.add_vertex(strand(theta,t))
	for row in ROWS:
		for i in WIDTH:
			var a=row*WIDTH+i
			var b=row*WIDTH+(i+1)%WIDTH
			if row>0:
				for k in [a,b,a+WIDTH]: st.add_index(k)
			for k in [b,b+WIDTH,a+WIDTH]: st.add_index(k)
	cached=st.commit()
	return cached

static func mount(head,hair):
	var n=MeshInstance3D.new()
	n.mesh=mesh()
	n.name="Crown"
	var material=hair.duplicate()
	material.vertex_color_use_as_albedo=true
	material.roughness=.65
	material.metallic_specular=.18
	n.material_override=material
	head.add_child(n)
