#!/usr/bin/env bash
# Keep the deliberately damaged QA slot outside any real saved games.
set -euo pipefail
cd "$(dirname "$0")/.."
logs="$(mktemp -d "${TMPDIR:-/tmp}/brisa-tests.XXXXXX")"
export XDG_DATA_HOME="$logs/data"
mkdir -p "$XDG_DATA_HOME"
echo "Registros en $logs"
check() {
    local suite="$1" marker="$2" log="$logs/$1.log"
    shift 2
    if ! timeout 180 godot --headless --path game "$@" >"$log" 2>&1 ||
        grep -Eq 'ERROR:|WARNING:|Assertion failed' "$log" ||
        ! grep -Fq "$marker" "$log"; then
        tail -n 25 "$log" >&2
        echo "Falló $suite" >&2
        exit 1
    fi
    grep -E 'OK|^Godot Engine' "$log" | tail -n 14
}
check assets "Godot Engine" --import
check simulation "SIM OK" --script ../tests/life.gd
BRISA_TEST_PROFILE=isolated check weather "WEATHER_SIM_OK EXPOSURE_OK REFUGE_OK" --script ../tests/weather.gd
XDG_DATA_HOME="$logs/scenery" BRISA_TEST_PROFILE=isolated check scenery "SCENERY_OK" --script ../tests/scenery.gd
XDG_DATA_HOME="$logs/taxi" BRISA_TEST_PROFILE=isolated check taxi "TAXI_UI_OK TAXI_SAVE_OK WHEELS_OK" --script ../tests/taxi.gd
grep -Fq "LANES_OK 780" "$logs/taxi.log"
grep -Fq "TAXI_FARES_OK WORLDS_OK" "$logs/taxi.log"
XDG_DATA_HOME="$logs/generations" BRISA_TEST_PROFILE=isolated check generations "GENERATIONS_UI_OK GAZE_OK VEHICLE_CAMERA_OK" --script ../tests/generations.gd
grep -Fq "BIRTHDAYS_OK RETIREMENT_OK AGING_TOGGLE_OK" "$logs/generations.log"
grep -Fq "FAMILY_TREE_OK STORY_SAVE_OK INHERITANCE_OK" "$logs/generations.log"
grep -Fq "STRIDE_SUPPORT_OK 20 CORNERS_OK" "$logs/generations.log"
BRISA_TEST_PROFILE=isolated check child_face "CHILD_FACE_OK 7 BLINK_OK GROWTH_OK PORTRAITS_OK" --script ../tests/child_face.gd
XDG_DATA_HOME="$logs/nursery" BRISA_TEST_PROFILE=isolated check nursery "NURSERY_UI_OK ANIMATION_OK GROWTH_OK" --script ../tests/nursery.gd
grep -Fq "BIRTH_OK GENES_OK CARE_SAVE_OK EARLY_YEARS_OK" "$logs/nursery.log"
grep -Fq "ADOPTION_OK SIBLINGS_OK AUTONOMOUS_CARE_OK TRAVEL_OK" "$logs/nursery.log"
grep -Fq "PET_AND_BABY_OK" "$logs/nursery.log"
grep -Fq "MATERNITY_MESH_OK 39" "$logs/nursery.log"
check skirt "HEM_OK THIGH_CLEARANCE_OK TRANSITIONS_OK" --script ../tests/skirt.gd
XDG_DATA_HOME="$logs/bedtime" BRISA_TEST_PROFILE=isolated check bedtime "BOOK_UI_OK TURN_PAUSE_OK NAP_SAVE_OK CANCEL_OK" --script ../tests/bedtime.gd
grep -Fq "BLANKET_CLEARANCE_OK 5" "$logs/bedtime.log"
grep -Fq "BOOK_GENERATIONS_OK CARISMA_OK WAKE_OK" "$logs/bedtime.log"
grep -Fq "BEDTIME_AUTONOMY_OK SNACK_PRIORITY_OK" "$logs/bedtime.log"
XDG_DATA_HOME="$logs/birth" BRISA_TEST_PROFILE=isolated check birth "BIRTH_UI_OK WAIT_RELOAD_OK HOLD_PAUSE_OK HOLD_RELOAD_OK CANCEL_OK" --script ../tests/birth.gd
grep -Fq "BIRTH_PLAN_OK MANUAL_QUEUE_OK TRAVEL_OK" "$logs/birth.log"
grep -Fq "BIRTH_LATE_OK ADOPTION_OK HOLD_ONCE_OK THREE_DAYS_OK" "$logs/birth.log"
grep -Fq "BIRTH_SUPPORT_OK" "$logs/birth.log"
XDG_DATA_HOME="$logs/words" BRISA_TEST_PROFILE=isolated check words "WORD_UI_OK CARD_CANCEL_OK CARD_RELOAD_OK SPEAKERS_OK" --script ../tests/words.gd
grep -Fq "WORD_TRADITION_OK THREE_GENERATIONS_OK STORY_ONCE_OK" "$logs/words.log"
grep -Fq "WORD_LEGACY_OK 5" "$logs/words.log"
XDG_DATA_HOME="$logs/hug" BRISA_TEST_PROFILE=isolated check hug "HUG_UI_OK HUG_PAUSE_OK HUG_CANCEL_OK HUG_SAVE_OK EMBRACE_OK" --script ../tests/hug.gd
grep -Fq "HUG_GROWTH_OK PRACTICE_OK SPORTS_OK" "$logs/hug.log"
grep -Fq "TODDLER_ROUTE_OK BLOCKED_OK RESERVATION_OK" "$logs/hug.log"
grep -Fq "TODDLER_STRIDE_OK 5" "$logs/hug.log"
grep -Fq "HUG_AUTONOMY_OK MEAL_FIRST_OK" "$logs/hug.log"
grep -Fq "SIBLING_FOOD_OK SHARED_PATH_OK RETURN_TRIP_OK" "$logs/hug.log"
XDG_DATA_HOME="$logs/legacy" BRISA_TEST_PROFILE=isolated check legacy "LEGACY_UI_OK MEMORIAL_OK SPIRIT_OK" --script ../tests/legacy.gd
grep -Fq "DEED_OK WILL_OK BEREAVEMENT_OK ESTATE_SAVE_OK" "$logs/legacy.log"
grep -Fq "FUNERAL_OK CANCEL_OK GROUP_OK VISIT_OK" "$logs/legacy.log"
grep -Fq "GUARDIAN_OK" "$logs/legacy.log"
XDG_DATA_HOME="$logs/visits" BRISA_TEST_PROFILE=isolated check visits "VISITS_UI_OK WAVE_OK CANDLES_OK APPLAUSE_OK GUEST_OK" --script ../tests/visits.gd
grep -Fq "BIRTHDAY_OK ROUNDTRIP_OK SEATS_OK SAVE_STAGES_OK" "$logs/visits.log"
grep -Fq "TRADITION_OK PAIR_DAY_OK" "$logs/visits.log"
grep -Fq "CANCEL_GROUP_OK LOSS_OK AUTONOMY_OK" "$logs/visits.log"
grep -Fq "BLOCKED_ROOM_OK SHARED_ADDRESS_OK TIMEOUT_OK" "$logs/visits.log"
XDG_DATA_HOME="$logs/lifespan" BRISA_TEST_PROFILE=isolated check lifespan "EIGHT_STAGES_OK GENETICS_OK DEEDS_OK 3" --script ../tests/lifespan.gd
grep -Fq "FAMILY_FACES_OK 11 EIGHT_STAGES_OK RELOADED_OK" "$logs/lifespan.log"
grep -Fq "BIRTH_LEGACY_OK TWO_WELCOMES_OK FAMILY_WORD_OK STORY_INHERITED_OK" "$logs/lifespan.log"
check care_priority "RESERVE_OK AUTO_WAKE_OK PLAYER_QUEUE_OK" --script ../tests/care_priority.gd
check systems "NEEDS_OK" --script ../tests/systems.gd
check kitchen "KITCHEN_OK" --script ../tests/kitchen.gd
check preferences "PREFERENCES_OK" --script ../tests/preferences.gd
check pets "PET_CARE_OK" --script ../tests/pets.gd
check mobile "MOBILE_OK" --script ../tests/mobile.gd
check inventory "INVENTORY_OK" --script ../tests/content.gd
check faces "EXPRESSION_OK" --script ../tests/faces.gd
check wardrobe "WARDROBE_MESH_OK" --script ../tests/wardrobe.gd
check furniture "PLACEMENT_OK" --script ../tests/furniture.gd
check domestic "POSTURES_OK" --script ../tests/domestic.gd
XDG_DATA_HOME="$logs/private" BRISA_TEST_PROFILE=isolated check music "MUSIC_TRANSITION_OK RADIO_OK" --script ../tests/music.gd
mkdir -p "$logs/local/BrisaStudio/SIMS5/Musica"
cp game/audio/azotea.ogg "$logs/local/BrisaStudio/SIMS5/Musica/radio_jazz_lounge__Noche azul.ogg"
XDG_DATA_HOME="$logs/local" check audio "PERSONAL_MUSIC_OK" -- --audio-check --check-local-song
grep -Fq "CLICK_OK" "$logs/audio.log"
check integration "QA_OK" -- --qa
grep -Fq "CLIMATE_OK WINTER_OK" "$logs/integration.log"
grep -Fq "WINTER_MESH_OK" "$logs/integration.log"
grep -Fq "FIRST_DAY_WIN_OK" "$logs/integration.log"
BRISA_TEST_PROFILE=isolated check controls "SETTINGS_RELOAD_OK" --script ../tests/controls.gd
grep -Fq "SEASON_PICKER_OK FIRST_DAY_OK" "$logs/controls.log"
bash tools/test-music-pack.sh > "$logs/pack.log" 2>&1 || { tail -20 "$logs/pack.log"; exit 1; }
grep -F "MUSIC_PACK_OK" "$logs/pack.log"
if grep -E "ERROR:|WARNING:" "$logs/pack.log"; then exit 1; fi
