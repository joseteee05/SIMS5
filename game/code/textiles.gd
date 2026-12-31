extends RefCounted

# A continuous textile surface, with a folded edge and ripples in the weave.
static var surfaces={}
static var materials={}

static func surface(shape,u,v):
	var side=2.*u-1.
	if shape=="wrap":
		# Rounded foot end, gathered fabric at the hem and a diagonal turn
		# of the top edge across the chest. Longitudinal axis is the spine.
		var a=TAU*u
		var lip=.025+.03*sin(a+.84)+.01*cos(2.*a)
		var y=lerpf(lip,-.334,v)
		var end=sqrt(maxf(0.,1.-pow(maxf(0.,(v-.708)/.292),2.)))
		var fold=.003*sin(7.*a+v*5.)+.002*sin(16.*a-v*6.)
		var seam=.009*exp(-pow((v-.061)/.034,2.))
		var gathers=.0045*cos(31.*v+3.*sin(a+.3))+.003*sin(61.*v+4.*sin(2.*a))
		var r=(.104-.009*v+fold+seam+gathers)*end
		return Vector3(sin(a)*r,y,.031*v+cos(a)*r*.937)
	if shape=="junior":
		var angle=(v-.5)*PI
		var folds=.006*cos(u*18.+v*6.)+.004*sin(u*37.-v*4.)
		var seam=.012*exp(-pow((u-.932)/.04,2.))
		var tuck=.006*pow(absf(side),4.)
		var top=.244+.011*side+folds+seam-tuck
		var drop=pow(maxf(0.,cos(angle)),.29)
		var x=side*.114+.006*sin(2.*angle+.3)
		return Vector3(x,.006+top*drop,sin(angle)*.269-.005)
	if shape=="pillow":
		var across=2.*v-1.
		var puff=pow(maxf(0.,(1.-pow(side,4.))*(1.-pow(across,4.))),.4)
		var wrinkle=.006*cos(u*63.+across*4.)*absf(across)+.004*sin(v*52.-side*5.)
		return Vector3(side*(.326+.016*across*across),puff*(.087+wrinkle)-.018*across,.272*across)
	if shape=="curtain":
		var fold=u*TAU*5.25+.29*sin(v*PI*1.23+u*5.)
		var drape=.037*sin(fold)+.013*sin(fold*2.08+.82)
		return Vector3(side*(.157+.084*v*v),-v*2.47+.012*sin(2.*fold)*pow(v,5.),drape*(1.+.44*v))
	var x=side*1.08
	var raised=shape in ["left","right","both"]
	var z=v*1.76-.39 if raised else v*1.96-.59
	var over=maxf(absf(x)-.749,0.)
	var hem=maxf(z-1.046,0.)
	var fold=.026*sin(10.*x+5.*z)+.018*cos(19.*z+3.*x)+.014*sin(22.*x-11.*z)
	var crease=.029*cos(42.*(z+.224+.047*sin(4.*x)))*exp(-63.*pow(z+.22,2.))
	var top=.694+fold*(1.-2.*over)+crease+.063*exp(-130.*pow(z+.5,2.))
	if raised:
		var span=.323+.055*exp(-pow((z+.07)/.373,2.))
		var left=exp(-pow((x+.343)/span,4.)) if shape!="right" else 0.
		var right=exp(-pow((x-.343)/span,4.)) if shape!="left" else 0.
		var bulk=maxf(left,right)
		if shape=="both": bulk=maxf(bulk,.84*exp(-pow(x/.481,6.)))
		var feet=.104*exp(-pow((z-.87)/.149,2.))
		top=lerpf(top,.697,.42*bulk)
		top+=bulk*(.218+.036*cos(4.6*z+.43)+feet)
		top+=.013*sin(x*40.+z*4.)*bulk
		top+=.029*exp(-pow((z+.332)/.043,2.))
		top-=.046*exp(-v*140.)
	var drop=pow(pow(over,2.)+pow(hem,2.),.5)
	var lip=1.-exp(-drop*15.)
	var edge=signf(x)*(over-.09*(1.-exp(-over*11.)))
	return Vector3(x-edge+.016*lip*sin(z*31.),top-drop*lip,z-hem+.132*(1.-exp(-hem*9.))+.011*lip*cos(x*27.))

static func mesh(shape):
	if surfaces.has(shape): return surfaces[shape]
	var w=64
	var h=36 if shape=="curtain" else 60
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in h+1:
		for col in w+1:
			var u=float(col)/w
			var v=float(row)/h
			st.set_uv(Vector2(u*(.46 if shape=="curtain" else 2.2),v*2.3))
			st.add_vertex(surface(shape,u,v))
	for row in h:
		for col in w:
			var a=row*(w+1)+col
			for i in [a,a+1,a+w+1,a+1,a+w+2,a+w+1]: st.add_index(i)
	st.generate_normals()
	st.generate_tangents()
	surfaces[shape]=st.commit()
	return surfaces[shape]

static func place(d,shape,point,tint):
	var item=MeshInstance3D.new()
	item.mesh=mesh(shape)
	if not materials.has(tint):
		var mat=StandardMaterial3D.new()
		mat.albedo_texture=preload("res://art/surfaces/rough_linen_diff_1k.jpg")
		mat.normal_enabled=true
		mat.normal_texture=preload("res://art/surfaces/rough_linen_nor_gl_1k.jpg")
		mat.albedo_color=Color(tint)
		mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		mat.roughness=.91
		mat.backlight_enabled=true
		mat.backlight=Color(.19,.16,.12)
		materials[tint]=mat
	item.material_override=materials[tint]
	item.transform=d.origin*Transform3D(Basis.IDENTITY,point)
	d.parent.add_child(item)
	return item
