#!/bin/sh
# Automatic random advancement, mode switching, stale EOFs and visible controls.
set -eu
cd "$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
test_dir="$(mktemp -d)"
worker_pid=''
watched_pid=''
cleanup() {
    [ -z "$worker_pid" ] || kill "$worker_pid" 2>/dev/null || true
    [ -z "$watched_pid" ] || kill "$watched_pid" 2>/dev/null || true
    rm -rf "$test_dir"
}
trap cleanup EXIT HUP INT TERM
sed '/^# MAIN/,$d' ani-cli-mx-core >"$test_dir/functions.sh"
. "$test_dir/functions.sh"
continuous_state_file="$test_dir/mode"
current_episode_file="$test_dir/current"
mpv_session_event_file="$test_dir/event"
mpv_session_action_file="$test_dir/action"
mpv_session_command_file="$test_dir/command"
media_kind=anime
player_function=mpv
ep_no=2
ep_list='1
2
3'
set_current_episode 2
jkanime_current_dir() { return 1; }
random_index() { printf '1\n'; }
start_continuous_worker_for_current_player() { return 0; }
quality_menu_available() { return 1; }
download_available_for_selected_provider() { return 1; }
queue_persistent_mpv_message() { printf '%s\n' "$1" >>"$test_dir/messages"; }
play_episode() {
    set_current_episode "$ep_no"
    printf '%s\n' "$ep_no" >>"$test_dir/played"
}
wait_count() {
    attempts=0
    while [ "$(wc -l <"$test_dir/played")" -lt "$1" ] && [ "$attempts" -lt 100 ]; do
        sleep 0.05
        attempts=$((attempts + 1))
    done
    [ "$(wc -l <"$test_dir/played")" -eq "$1" ]
}
set_continuous_mode 1
toggle_random_mode_from_menu >/dev/null 2>&1
random_mode_enabled
continuous_enabled
[ "$(automatic_episode_number 2)" = 1 ]
# A single-episode catalog can be selected manually but cannot autoplay another episode.
ep_list=2
! automatic_episode_number 2
ep_list='1
2
3'
options="$(playback_menu_options persistent)"
printf '%s\n' "$options" | grep -q 'Desactivar modo aleatorio'
printf '%s\n' "$options" | grep -q 'Activar modo continuo'
! printf '%s\n' "$options" | grep -q 'Episodio aleatorio'
# Toggling the ordinary continuous mode switches from random to ordered advancement.
toggle_continuous_mode_from_menu >/dev/null 2>&1
! random_mode_enabled
[ "$(automatic_episode_number 2)" = 3 ]
toggle_random_mode_from_menu >/dev/null 2>&1
: >"$test_dir/played"
sleep 15 &
watched_pid=$!
persistent_playback_worker_loop "$watched_pid" >"$test_dir/worker.log" 2>&1 &
worker_pid=$!
printf '2\n' >"$mpv_session_event_file"
wait_count 1
[ "$(tail -n1 "$test_dir/played")" = 1 ]
printf '1\n' >"$mpv_session_event_file"
wait_count 2
[ "$(tail -n1 "$test_dir/played")" = 2 ]
# A late EOF from a replaced file must not advance the current video.
printf '1\n' >"$mpv_session_event_file"
sleep 0.3
[ "$(wc -l <"$test_dir/played")" -eq 2 ]
# Manual Next still means catalog order while random autoplay is active.
printf 'next\n' >"$mpv_session_action_file"
wait_count 3
[ "$(tail -n1 "$test_dir/played")" = 3 ]
toggle_random_mode_from_menu >/dev/null 2>&1
! continuous_enabled
printf '3\n' >"$mpv_session_event_file"
sleep 0.3
[ "$(wc -l <"$test_dir/played")" -eq 3 ]
# Catalog failure stops automatic advancement without loading a guessed episode.
kill "$worker_pid"
wait "$worker_pid" 2>/dev/null || true
random_episode_number() { return 1; }
set_continuous_mode 2
persistent_playback_worker_loop "$watched_pid" >"$test_dir/worker.log" 2>&1 &
worker_pid=$!
printf '3\n' >"$mpv_session_event_file"
attempts=0
while continuous_enabled && [ "$attempts" -lt 100 ]; do
    sleep 0.05
    attempts=$((attempts + 1))
done
! continuous_enabled
[ "$(wc -l <"$test_dir/played")" -eq 3 ]
media_kind=movie
! playback_menu_options persistent | grep -q 'modo_aleatorio'
printf 'Random autoplay, ordered controls, mode switching and failure handling passed.\n'
