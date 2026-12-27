@tool
extends EditorPlugin

class Exporter extends EditorExportPlugin:
	const Library=preload("res://code/music_library.gd")
	func _get_name():
		return "BrisaOriginalMusic"
	func _export_begin(_features,_debug,_path,_flags):
		var folder=Library.source_dir()
		if not DirAccess.dir_exists_absolute(folder): return
		var source=DirAccess.open(folder)
		for filename in source.get_files():
			if filename.get_extension().to_lower()!="ogg" or source.is_link(filename): continue
			var path=folder.path_join(filename)
			if not Library.valid_header(path) or not Library.stream({"path":path}):
				push_error("OGG Vorbis no válido o mayor de 32 MiB en musica/ "+filename)
				continue
			add_file(Library.PACKED.path_join(filename.get_basename()+".track"),FileAccess.get_file_as_bytes(path),false)

var exporter
func _enter_tree():
	exporter=Exporter.new()
	add_export_plugin(exporter)

func _exit_tree():
	remove_export_plugin(exporter)
	exporter=null
