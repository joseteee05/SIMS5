extends SceneTree
const Options=preload("res://code/preferences.gd")
const TEST_PATH="user://preferencias-test.cfg"
func _init():
	var source=Options.new()
	source.quality=1
	source.music=.33
	source.effects=0.
	source.fullscreen=true
	assert(source.save(TEST_PATH))
	var saved=Options.new()
	saved.load_file(TEST_PATH)
	assert(saved.quality==1 and saved.fullscreen and saved.effects==0 and is_equal_approx(saved.music,.33))
	var bad=ConfigFile.new()
	bad.set_value("video","calidad",-4)
	bad.set_value("video","pantalla_completa",45)
	bad.set_value("audio","music",1.3)
	bad.set_value("audio","effects","mal")
	assert(bad.save(TEST_PATH)==OK)
	var defaults=Options.new()
	defaults.load_file(TEST_PATH)
	assert(defaults.quality==2 and not defaults.fullscreen and defaults.music==1 and defaults.effects==1)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))
	print("PREFERENCES_OK")
	quit()
