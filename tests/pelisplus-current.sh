#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
task_tmp=$(mktemp -d)
trap 'rm -rf "$task_tmp"' EXIT HUP INT TERM
sed -n '/^pelisplus_decrypt_link()/,/^unpack_pelisplus_packer()/p' ani-cli-mx-core | sed '$d' > "$task_tmp/functions"
sed -n '/^resolve_pelisplus_media()/,/^get_episode_url()/p' ani-cli-mx-core | sed '$d' >> "$task_tmp/functions"
. "$task_tmp/functions"
# Encrypt an independent known URL using the current challenge+salt key.
key=$(printf challengesalt | openssl dgst -sha256 | awk '{print $NF}')
printf 'https://voe.test/e/fixture' | openssl enc -aes-256-cbc -K "$key" -iv 00000000000000000000000000000000 -out "$task_tmp/body"
dd if=/dev/zero of="$task_tmp/raw" bs=16 count=1 2>/dev/null
cat "$task_tmp/body" >> "$task_tmp/raw"
encrypted=$(openssl base64 -A -in "$task_tmp/raw")
[ "$(pelisplus_decrypt_link "$encrypted" challenge '' salt)" = https://voe.test/e/fixture ]
id=pelisplus:movie:el-fundador
ep_no=movie
ANI_CLI_PELISPLUS_LANGUAGE=LAT
agent=test
resolver_timeout=10
pelisplus_probe_timeout=10
debug_log() { :; }
media_kind_from_id() { printf movie; }
pelisplus_episode_page_url() { printf https://pelis.test/pelicula/el-fundador; }
pelisplus_request() { printf "video[1] = 'https://embed69.test/f/fixture/';"; }
curl() { printf "const LINK_CHALLENGE = 'challenge'; const LINK_SALT = 'salt'; let dataLink = [{\"file_id\":1,\"video_language\":\"LAT\",\"sortedEmbeds\":[{\"servername\":\"voe\",\"link\":\"%s\"}],\"downloadEmbeds\":[]}];" "$encrypted"; }
pelisplus_direct_mirrors() { :; }
extract_animeav1_voe_link() { [ "$1" = https://voe.test/e/fixture ]; printf '%s\n' https://cdn.test/master.m3u8 https://voe.test/e/fixture; }
probe_link_with_mpv() { [ "$1" = https://cdn.test/master.m3u8 ] && [ "$2" = https://voe.test/e/fixture ]; }
result=$(resolve_pelisplus_media)
printf '%s\n' "$result" | grep -q '^validated >https://cdn.test/master.m3u8>'
printf '%s\n' "$result" | grep -q '^language >https://cdn.test/master.m3u8>LAT$'
printf 'PelisPlus LINK cipher and VOE fallback passed.\n'
