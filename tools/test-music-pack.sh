#!/usr/bin/env bash
# Export a miniature project so this test never alters the contributor's library.
set -euo pipefail
cd "$(dirname "$0")/.."
temp="$(mktemp -d "${TMPDIR:-/tmp}/brisa-music.XXXXXX")"
export XDG_DATA_HOME="$temp/profile"
mkdir -p "$temp"/{musica,game/code,game/addons} "$XDG_DATA_HOME/BrisaTest/Musica"
cp -r game/addons/original_music "$temp/game/addons/"
cp game/code/music_library.gd "$temp/game/code/"
cp game/export_presets.cfg "$temp/game/"
cp game/audio/ventanas.ogg "$temp/musica/menu__Mañana azul.ogg"
cp game/audio/planos.ogg "$temp/musica/radio_pop_hits__Balcones.OGG"
cp game/audio/azotea.ogg "$XDG_DATA_HOME/BrisaTest/Musica/Privada.ogg"
cat > "$temp/game/project.godot" <<'CFG'
config_version=5
[application]
config/name="BrisaTest"
config/use_custom_user_dir=true
config/custom_user_dir_name="BrisaTest"
[editor_plugins]
enabled=PackedStringArray("res://addons/original_music/plugin.cfg")
CFG
cat > "$temp/game/check.gd" <<'GD'
extends SceneTree
const Library=preload("res://code/music_library.gd")
func _initialize():
	var catalog=Library.new()
	catalog.refresh("","")
	if catalog.lists.personal.size()!=2 or catalog.lists.menu[0].title!="Mañana azul" or catalog.lists.radio_pop_hits[0].title!="Balcones":
		push_error("La biblioteca exportada no coincide con los dos OGG de prueba")
		quit(1)
		return
	for entry in catalog.lists.personal:
		if not entry.path.begins_with("res://brisa_tracks/") or not Library.stream(entry):
			quit(2)
			return
	print("MUSIC_PACK_OK")
	quit()
GD
for stage in --import --export-pack; do
    args=("$stage")
    if [[ "$stage" == "--export-pack" ]]; then args+=("Windows Desktop" "$temp/test.pck"); fi
    godot --headless --path "$temp/game" "${args[@]}"
done
godot --headless --main-pack "$temp/test.pck" --script res://check.gd
