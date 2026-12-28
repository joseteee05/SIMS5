extends RefCounted

const PATH="user://preferencias.cfg"
var quality=2
var music=db_to_linear(-12.)
var effects=1.
var fullscreen=false
var dirty=false
func load_file(path=PATH):
	var data=ConfigFile.new()
	if data.load(path)!=OK: return
	var scale=data.get_value("video","calidad",2)
	if scale is int and scale in range(3): quality=scale
	var full=data.get_value("video","pantalla_completa",false)
	if full is bool: fullscreen=full
	for channel in ["music","effects"]:
		var value=data.get_value("audio",channel,get(channel))
		if (value is float or value is int) and is_finite(value):
			set(channel,clampf(value,0.,1.))
func save(path=PATH):
	var data=ConfigFile.new()
	data.set_value("video","calidad",quality)
	data.set_value("video","pantalla_completa",fullscreen)
	data.set_value("audio","music",music)
	data.set_value("audio","effects",effects)
	var ok=data.save(path)==OK
	dirty=not ok
	return ok
func apply_image(g):
	var full_quality=quality==2 and RenderingServer.get_current_rendering_method()=="forward_plus"
	g.env.ssao_enabled=full_quality
	g.env.ssr_enabled=full_quality
	g.sun.shadow_enabled=quality>0
	g.get_viewport().scaling_3d_scale=[.6,.82,1.][quality]
	g.get_viewport().mesh_lod_threshold=[2.5,1.6,1.][quality]
	g.get_viewport().use_occlusion_culling=true
func apply_audio(g):
	g.music.volume_db=linear_to_db(maxf(.00001,music))
	g.chime.volume_db=linear_to_db(maxf(.00001,effects))
func change_quality(value,g):
	quality=clampi(value,0,2)
	apply_image(g)
	if g.city:
		g.update_sky(true)
		g.weather_view(0.)
	dirty=true
func change_volume(value,channel,g):
	if not channel in ["music","effects"]: return
	set(channel,clampf(value,0.,1.))
	apply_audio(g)
	dirty=true
