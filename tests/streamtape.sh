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
resolver_timeout=1
pelisplus_probe_timeout=1
doramasia_refr=https://doramasia.com
agent=test
fixture="document.getElementById('botlink').innerHTML = '//streamt'+ ('xyzaape.com/get_video?id=nine&token=real').substring(4);"
curl() { printf '%s' "$fixture"; }
result=$(extract_doramasia_streamtape_link https://streamtape.com/e/nine)
[ "$result" = "$(printf '%s\n' 'https://streamtape.com/get_video?id=nine&token=real&stream=1' https://streamtape.com/e/nine)" ]
fixture="document.getElementById('botlink').innerHTML = '//streamt'+ ('xcdape.com/get_video?id=nine&amp;token=real').substring(2).substring(1);"
[ "$(extract_doramasia_streamtape_link https://streamtape.com/e/nine | head -1)" = 'https://streamtape.com/get_video?id=nine&token=real&stream=1' ]
doramasia_catalog() { printf '1230\tSUB\thttps://voe.test/e/nine\n8309\tSUB\thttps://streamtape.com/e/nine\n'; }
extract_animeav1_voe_link() { printf 'unexpected VOE request\n' > "$task_tmp/unexpected"; return 1; }
probe_link_with_mpv() { [ "$1" = 'https://streamtape.com/get_video?id=nine&token=real&stream=1' ] && [ "$2" = https://streamtape.com/e/nine ]; }
result=$(resolve_doramasia_media)
[ ! -e "$task_tmp/unexpected" ]
printf '%s\n' "$result" | grep -q '^source >.*>Streamtape$'
printf '%s\n' "$result" | grep -q '^language >.*>SUB$'
printf '%s\n' "$result" | grep -q '^validated >'
catalog_count="$task_tmp/catalog-count"
printf 0 > "$catalog_count"
doramasia_catalog() {
    n=$(cat "$catalog_count"); n=$((n + 1)); printf '%s' "$n" > "$catalog_count"
    if [ "$n" = 1 ]; then printf '4721\tSUB\thttps://primeload.test/embed/nine\n'
    else printf '8309\tSUB\thttps://streamtape.com/e/nine\n'; fi
}
result=$(resolve_doramasia_media)
[ "$(cat "$catalog_count")" = 2 ]
printf '%s\n' "$result" | grep -q '^source >.*>Streamtape$'
fixture="document.getElementById('botlink').innerHTML = '//evil.test'+ ('/get_video?id=one').substring(0);"
if extract_doramasia_streamtape_link https://streamtape.com/e/nine > "$task_tmp/bad"; then exit 1; fi
[ ! -s "$task_tmp/bad" ]
printf 'Streamtape signed-query parsing and Nine to Six SUB routing passed.\n'
