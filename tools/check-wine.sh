#!/usr/bin/env bash
# Run only in a dedicated Wine prefix with no other Brisa installation.
set -euo pipefail
cd "$(dirname "$0")/.."
: "${WINEPREFIX:?Define WINEPREFIX con una instalación Wine de pruebas independiente}"
wine="${WINELOADER:-wine64}"
drive="$WINEPREFIX/drive_c"
logs="$(mktemp -d "$PWD/build/check.XXXXXX")"
game="$drive/BrisaCheck"
if [[ ! -d "$drive" || -e "$game" ]]; then
    echo "Se necesita un prefijo de pruebas inicializado y sin BrisaCheck" >&2
    exit 1
fi
echo "Registros en $logs"
timeout 155 "$wine" build/SIMS5_Setup.exe /S '/D=C:\BrisaCheck'
cmp "$game/SIMS5.exe" build/SIMS5.exe
cmp "$game/SIMS5.pck" build/SIMS5.pck
echo INSTALL_OK
# Read the actual roaming profile path from the test prefix.
save_dir="$(find "$drive/users" -mindepth 3 -maxdepth 3 -type d -ipath '*/AppData/Roaming' ! -ipath '*/Public/*' -print -quit)"
test -n "$save_dir"
mkdir -p "$save_dir/BrisaStudio/SIMS5/partidas"
marker="$(mktemp "$save_dir/BrisaStudio/SIMS5/partidas/probe.XXXXXX")"
echo SAVE_OK > "$marker"

check() {
    local key="$1" log="$logs/$1.log"
    shift
    if ! timeout "${BRISA_CHECK_TIMEOUT:-245}" "$wine" "$game/SIMS5.exe" "$@" >"$log" 2>&1; then
        tail -n 16 "$log" >&2
        exit 1
    fi
    if grep -Eq 'SCRIPT ERROR:|SHADER ERROR:|leaked at exit|still in use at exit|FATAL' "$log"; then
        tail -n 16 "$log" >&2
        exit 1
    fi
    echo "OK $key"
}
check cities --headless -- --qa
grep -q QA_OK "$logs/cities.log"
test "$(grep -c CITY_OK "$logs/cities.log")" -eq 6
check audio --headless -- --audio-check
grep -q CLICK_OK "$logs/audio.log"
test "$(grep -c AUDIO_OK "$logs/audio.log")" -eq 3
check window --audio-driver Dummy --resolution 960x540 --quit-after 3
grep -E 'Vulkan .*Forward|Direct3D 12|D3D12 .*Forward' "$logs/window.log" | head -5
check vulkan --audio-driver Dummy --rendering-driver vulkan --resolution 960x540 --quit-after 6
if grep -E 'ERROR:|WARNING:' "$logs/cities.log" "$logs/audio.log" || grep -E 'ERROR:' "$logs/vulkan.log"; then exit 1; fi
if [[ "${1:-}" == "--home" || "${1:-}" == "--ui" || "${1:-}" == "--faces" ]]; then
    case "$1" in
        --ui) series=ui; expected=9 ;;
        --faces) series=faces; expected=4 ;;
        --home) series=home; expected=6 ;;
    esac
    # Godot accepts slash-separated native paths on Windows.
    captures="$(mktemp -d "$drive/Images.XXXXXX")"
    export BRISA_CAPTURE="C:/${captures##*/}"
    check "$series" --audio-driver Dummy --rendering-driver vulkan --disable-vsync -- "$1"
    if grep -E 'ERROR:' "$logs/$series.log"; then exit 1; fi
    test "$(find "$captures" -name '*.png' | wc -l)" -eq "$expected"
    cp "$captures"/*.png "$logs/"
    echo CAPTURES_OK
fi
timeout 60 "$wine" "$game/Uninstall.exe" /S
for i in {1..30}; do
    if [[ ! -e "$game/SIMS5.exe" && ! -e "$game/SIMS5.pck" ]]; then break; fi
    sleep 1
done
test ! -e "$game/SIMS5.exe"
test ! -e "$game/SIMS5.pck"
grep -x SAVE_OK "$marker"
echo UNINSTALL_OK
