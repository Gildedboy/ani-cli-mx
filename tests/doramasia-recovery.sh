#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
task_tmp=$(mktemp -d)
trap 'rm -rf "$task_tmp"' EXIT HUP INT TERM
sed '/^# MAIN/,$d' ani-cli-mx-core > "$task_tmp/functions"
. "$task_tmp/functions"
debug_log() { :; }
id=doramasia:dorama:nine-to-six
ep_no=s1e1
ANI_CLI_DORAMA_LANGUAGE=SUB
pelisplus_probe_timeout=1
counter="$task_tmp/counter"
printf 0 > "$counter"
doramasia_catalog() { printf '1230\tSUB\thttps://voe.test/e/nine-to-six\n'; }
extract_animeav1_voe_link() {
    count=$(cat "$counter"); count=$((count + 1)); printf '%s' "$count" > "$counter"
    printf 'https://cdn.test/attempt-%s/master.m3u8\nhttps://voe.test/e/nine-to-six\n' "$count"
}
probe_link_with_mpv() {
    [ "$2" = https://voe.test/e/nine-to-six ]
    [ "$1" = https://cdn.test/attempt-2/master.m3u8 ]
}
pelisplus_media_request() { printf '#EXTM3U\n#EXT-X-STREAM-INF:RESOLUTION=1280x720\n720.m3u8\n'; }
result=$(resolve_doramasia_media 2> "$task_tmp/messages")
[ "$(cat "$counter")" = 2 ]
printf '%s\n' "$result" | grep -q '^validated >https://cdn.test/attempt-2/master.m3u8>'
printf '%s\n' "$result" | grep -q '^language >.*>SUB$'
probe_link_with_mpv() { return 1; }
printf 0 > "$counter"
if result=$(resolve_doramasia_media 2> "$task_tmp/messages"); then exit 1; fi
[ "$(cat "$counter")" = 2 ]
[ -z "$result" ]
grep -q 'no pudo decodificar' "$task_tmp/messages"
doramasia_catalog() { return 3; }
doramasia_refr=https://doramasia.test
agent=test
curl() { printf '%s' '<script>{"episodeUnavailable":"Este episodio aún no está disponible."}</script>'; }
if resolve_doramasia_media > "$task_tmp/output" 2> "$task_tmp/messages"; then exit 1; fi
grep -q 'No se pudo confirmar su disponibilidad' "$task_tmp/messages"
curl() { printf '%s' '<h4>Este episodio aún no está disponible.</h4><p>Telegram</p>'; }
if resolve_doramasia_media > "$task_tmp/output" 2> "$task_tmp/messages"; then exit 1; fi
[ "$(cat "$task_tmp/messages")" = 'Este episodio aún no está disponible.' ]
printf 'Doramasia signed-link renewal and accurate failures passed.\n'
