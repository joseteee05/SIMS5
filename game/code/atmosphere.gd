extends RefCounted

const Snow=preload("snow.gd")
const Climate=preload("climate.gd")
var sky=ShaderMaterial.new()
var field
var state={}
var last_key=[]
var mirror
var reflection
var surfaces=[]
var powdered=[]
var snow_mm=0.
var last_pose=Transform3D.IDENTITY
var refresh_time=0.
var reflecting=false
var last_size=Vector2i.ZERO

func build(g):
	var generator=FastNoiseLite.new()
	generator.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	generator.frequency=.017
	generator.fractal_octaves=6
	generator.fractal_gain=.56
	generator.seed=5171
	var map=generator.get_seamless_image(384,384)
	map.generate_mipmaps()
	field=ImageTexture.create_from_image(map)
	sky.shader=preload("res://art/atmosphere.gdshader")
	sky.set_shader_parameter("cirrus",preload("res://art/kloofendal_48d_partly_cloudy_puresky.hdr"))
	sky.set_shader_parameter("field",field)
	g.env.sky=Sky.new()
	g.env.sky.radiance_size=Sky.RADIANCE_SIZE_128
	g.env.sky.process_mode=Sky.PROCESS_MODE_INCREMENTAL
	g.env.sky.sky_material=sky
	g.env.background_energy_multiplier=.71
	g.env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	g.env.fog_enabled=true
	g.env.fog_sky_affect=.1
	g.env.fog_sun_scatter=.13
	if RenderingServer.get_current_rendering_method()=="forward_plus":
		g.env.glow_enabled=true
		g.env.glow_intensity=.34
		g.env.volumetric_fog_albedo=Color("c9d6e7")
		g.env.volumetric_fog_length=65.
		g.env.volumetric_fog_anisotropy=.61
	for k in ["asphalt","stone","grass","slate","tile"]:
		var material=g.City.Studio.shape(k).material
		material.set_shader_parameter("drift_map",field)
		material.set_shader_parameter("powder",preload("res://art/surfaces/snow_02_diff_1k.jpg"))
		material.set_shader_parameter("powder_normal",preload("res://art/surfaces/snow_02_nor_gl_1k.jpg"))
		powdered.append(material)
		if k in ["asphalt","stone"]:
			material.set_shader_parameter("field",field)
			material.set_shader_parameter("road",k=="asphalt")
			surfaces.append(material)

func apply(g,force=false,preview=null,when=0):
	var sim=g.sim
	var key=[sim.climate_time(),sim.world(),sim.s.length,g.preferences.quality]
	if key==last_key and not force: return
	var city=preview if preview else g.city
	var date=when if preview else sim.climate_time()
	var days=7 if preview else sim.s.length
	last_key=[] if preview else key
	state=Climate.frame(city.world,date,days)
	var s=state
	if not preview: sim.s.weather=s.kind
	var forward=RenderingServer.get_current_rendering_method()=="forward_plus"
	var day=s.day
	var direct=2.12 if forward else 1.56
	var solar=Basis.from_euler(Vector3(-s.elevation,s.azimuth,0.)).z
	var dusk=exp(-absf(s.elevation)*6.5)*(1.-s.clouds*.89)
	var moon_phase=date*TAU/(1440.*28.)+1.6
	sky.set_shader_parameter("phase",moon_phase)
	sky.set_shader_parameter("solar",solar)
	sky.set_shader_parameter("daylight",day)
	sky.set_shader_parameter("cloudiness",s.clouds)
	sky.set_shader_parameter("drift",date*.00037)
	sky.set_shader_parameter("mist",s.mist)
	if s.elevation>0.:
		g.sun.rotation=Vector3(-s.elevation,s.azimuth,0.)
		g.sun.light_energy=direct*(1.-pow(s.clouds,1.52)*.90)*smoothstep(0.,.39,s.elevation)
		g.sun.light_color=Color("ff8644").lerp(Color("fff3e0"),smoothstep(.0,.65,s.elevation))
	else:
		g.sun.rotation=Vector3(-.555,PI*.5-moon_phase,0.)
		g.sun.light_energy=.24*(1.-day)*(1.-s.clouds*.88)
		g.sun.light_color=Color("adc3ff")
	g.sun.light_angular_distance=1.2+3.8*s.clouds
	# Don't render cascades for a moon hidden by thick cloud or a sun at the horizon.
	g.sun.shadow_opacity=smoothstep(.055,.185,g.sun.light_energy)
	g.sun.shadow_enabled=g.preferences.quality>0 and g.sun.shadow_opacity>0.
	g.env.ambient_light_color=Color("a7bbec").lerp(Color("c8deff"),day).lerp(Color("fdb5a8"),dusk*.56)
	g.env.ambient_light_energy=.34+day*(.36+.13*s.clouds)
	g.env.fog_light_color=Color("657eac").lerp(Color("c5e1f4"),day).lerp(Color("ffb595"),dusk*.7)
	g.env.fog_density=.00215+.003*s.clouds+.030*s.mist+.004*s.snow
	g.env.volumetric_fog_enabled=forward and g.preferences.quality==2 and maxf(s.mist,dusk)>.2
	g.env.volumetric_fog_density=.004*s.mist+.0018*dusk
	snow_mm=Snow.depth(city.world,date,days)
	ground_cover(city,snow_mm)
	city.traffic=Climate.DRIVING[s.kind]*Snow.driving(snow_mm)
	var lamps=1.-smoothstep(.11,.59,day*(1.-.52*s.clouds))
	for lantern in g.streetlights:
		lantern.visible=lamps>.01
		lantern.light_energy=lamps*10.6
	city.lighting.update(lamps,maxf(s.mist,maxf(s.snow,s.water)),g.preferences.quality)
	if city.world==2: g.City.Studio.shape("tower").material.set_shader_parameter("lamps",lamps)
	g.City.Studio.shape("glass").material.set_shader_parameter("lamps",lamps)
	for material in g.City.Studio.foliage.values():
		material.set_shader_parameter("wind",s.wind/14.)
		material.set_shader_parameter("autumn",1. if s.season==2 and not city.sea else 0.)
	for surface in surfaces:
		surface.set_shader_parameter("wetness",s.wet)
		surface.set_shader_parameter("rain",s.water)
	update_particles(g)

func ground_cover(city,mm):
	var cover=Snow.coverage(mm)
	for material in powdered: material.set_shader_parameter("cover",cover)
	for material in city.Studio.foliage.values():
		material.set_shader_parameter("frost",.87*cover)
	if not city.sea:
		var altitude=25. if city.world==4 else 100.
		city.terrain.material_override.set_shader_parameter("snow_line",lerpf(altitude,1.3,cover))

func update_particles(g):
	var effect=g.storms
	var snow=state.snow>.1
	var hail=state.kind==Climate.HAIL
	var strength=maxf(state.water,state.snow)
	effect.emitting=strength>.03
	effect.visible=effect.emitting
	if not effect.emitting: return
	var shape="snow" if snow else ("hail" if hail else "rain")
	var quality=g.preferences.quality
	var size=[.35,.67,1.][quality]
	effect.amount_ratio=clampf(strength*size,0.,1.)
	if effect.name!=shape:
		effect.name=shape
		effect.lifetime=4.8 if snow else 1.65
		effect.preprocess=effect.lifetime
		var material=effect.process_material
		material.gravity=Vector3(.28,-1.15,0) if snow else Vector3(0,-9.8,0)
		material.initial_velocity_min=.9 if snow else 8.
		material.initial_velocity_max=1.6 if snow else 11.
		material.spread=14. if snow else 2.
		effect.draw_pass_1.size=Vector2(.046,.046) if snow or hail else Vector2(.011,.19)
		effect.draw_pass_1.material.set_shader_parameter("flake",snow or hail)
		effect.restart()
	effect.process_material.direction=Vector3(-state.wind*.013,-1.,-.08).normalized()

# The mirror camera sees the same 3D world except the road itself and all UI.
# Two reflections (world Y, then image Y) preserve a right-handed camera basis.
func puddles(g,dt):
	var enabled=g.preferences.quality==2 and state.get("wet",0.)>.035 and not g.room and not g.portrait and g.cam.position.y<16. and g.cover.world<0
	if not enabled:
		if not reflecting: return
		reflecting=false
		refresh_time=0.
		mirror.render_target_update_mode=SubViewport.UPDATE_DISABLED
		for surface in surfaces: surface.set_shader_parameter("planar",false)
		return
	if not mirror:
		mirror=SubViewport.new()
		mirror.disable_3d=false
		mirror.gui_disable_input=true
		mirror.mesh_lod_threshold=3.
		mirror.use_occlusion_culling=true
		mirror.render_target_update_mode=SubViewport.UPDATE_DISABLED
		g.add_child(mirror)
		reflection=Camera3D.new()
		reflection.cull_mask=1
		reflection.far=185.
		mirror.add_child(reflection)
		for surface in surfaces: surface.set_shader_parameter("reflection",mirror.get_texture())
	# Use the physical render target. The stretched HUD stays at its design resolution.
	var size=Vector2(g.get_viewport().size)
	var target=Vector2i(size*minf(.5,880./maxf(1.,size.x)))
	if target!=last_size:
		mirror.size=target.max(Vector2i(16,16))
		last_size=target
		refresh_time=0.
	var camera=g.cam.global_transform
	refresh_time-=dt
	if refresh_time<=0. or not last_pose.is_equal_approx(camera) or not is_equal_approx(g.cam.fov,reflection.fov):
		last_pose=camera
		var flipped=Transform3D(Basis.from_scale(Vector3(1,-1,1)),Vector3(0,.134,0))
		var pose=flipped*camera
		pose.basis.y= -pose.basis.y
		reflection.global_transform=pose
		reflection.fov=g.cam.fov
		reflection.keep_aspect=g.cam.keep_aspect
		mirror.render_target_update_mode=SubViewport.UPDATE_ONCE
		refresh_time=.085
	if not reflecting:
		reflecting=true
		for surface in surfaces: surface.set_shader_parameter("planar",true)

func release():
	for surface in surfaces:
		surface.set_shader_parameter("planar",false)
		surface.set_shader_parameter("reflection",null)
	surfaces.clear()
	powdered.clear()
