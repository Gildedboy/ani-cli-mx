#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
task_tmp=$(mktemp -d)
trap 'rm -rf "$task_tmp"' EXIT HUP INT TERM
sed -n '/^doramasia_catalog()/,/^resolve_doramasia_media()/p' ani-cli-mx-core | sed '$d' > "$task_tmp/functions.sh"
sed -n '/^pelisplus_encrypted_mirror_link()/,/^unpack_pelisplus_packer()/p' ani-cli-mx-core | sed '$d' >> "$task_tmp/functions.sh"
cat > "$task_tmp/curl" <<'PY'
#!/usr/bin/env python3
import os, sys, json, base64
q=json.loads(sys.argv[sys.argv.index('--data-binary')+1])['query']
if 'searchFullDoramas' in q:
    if 'page:2' in q:
        if os.environ.get('FAIL_PAGE') == '1': sys.exit(22)
        if os.environ.get('THROTTLE_PAGE') == '1':
            print(json.dumps({'errors':[{'message':'ThrottlerException: Too Many Requests'}], 'data':None}))
            sys.exit(0)
        rows=[{'slug':'another','name':'Another','name_es':'Otro \u4e01 \uc54d'}]
    else: rows=[{'slug':'true-beauty','name':'True Beauty','name_es':'Belleza verdadera'}]
    d={'searchFullDoramas':{'items':rows,'pageInfo':{'pageCount':2}}}
elif 'detailDorama' in q: d={'detailDorama':{'_id':'show','seasons':[{'season_number':1}]}}
elif 'paginationEpisode' in q: d={'paginationEpisode':{'items':[{'season_number':1,'episode_number':2,'count_links':0},{'season_number':1,'episode_number':1,'count_links':1}],'pageInfo':{'pageCount':1}}}
elif 'detailEpisode' in q: d={'detailEpisode':{'_id':'episode'}}
else:
    url='https://voe.sx/e/fixture'
    payload=base64.urlsafe_b64encode(json.dumps({'link':base64.b64encode(url.encode()).decode()}).encode()).decode().rstrip('=')
    rows=[{'server':'1230','lang':lang,'link':'https://embedshortener.co/e/header.'+payload+'.signature','subtitles':[{'language_code':'es','type':'HARDSUB'}]} for lang in ['38','13109']]
    d={'getEpisodeLinks':{'links_online':rows}}
sys.stdout.buffer.write(json.dumps({'data':d}, ensure_ascii=False).encode('utf-8'))
PY
# Native Windows Python cannot launch a shebang-only fake curl through PATH.
# Route the extracted provider's subprocess through Python on every platform.
python3 - "$task_tmp/functions.sh" "$task_tmp/curl" <<'PYFIX'
from pathlib import Path
import sys
functions = Path(sys.argv[1])
fixture = str(Path(sys.argv[2]).resolve())
source = functions.read_text()
assert '["curl",' in source
functions.write_text(source.replace('["curl",', '[sys.executable, ' + repr(fixture) + ','))
PYFIX
chmod +x "$task_tmp/curl"
sed -n '/^pelisplus_direct_mirrors()/,/^resolve_pelisplus_direct_mirrors()/p' ani-cli-mx-core | sed '$d' >> "$task_tmp/functions.sh"
PATH="$task_tmp:$PATH"
export PATH
dep_ch() { command -v "$1" >/dev/null; }
. "$task_tmp/functions.sh"
export PYTHONUTF8=0
export PYTHONIOENCODING=cp1252
results=$(doramasia_catalog search 'belleza verdadera')
printf '%s\n' "$results" | grep -q '^doramasia:dorama:true-beauty'
printf '%s\n' "$results" | grep -q "$(printf 'Otro \344\270\201 \354\225\215')"
[ "$(printf '%s\n' "$results" | wc -l | tr -d ' ')" = 2 ]
if FAIL_PAGE=1 doramasia_catalog search beauty > "$task_tmp/partial" 2>/dev/null; then exit 1; fi
[ ! -s "$task_tmp/partial" ]
if THROTTLE_PAGE=1 doramasia_catalog search 'mi rey' > "$task_tmp/partial" 2> "$task_tmp/error"; then exit 1; fi
[ ! -s "$task_tmp/partial" ]
grep -q '2 del catálogo (Too Many Requests)' "$task_tmp/error"

[ "$(doramasia_catalog episodes doramasia:dorama:true-beauty)" = s1e1 ]
[ "$(doramasia_catalog mirrors doramasia:dorama:true-beauty s1e1 SUB)" = "$(printf '1230\tSUB\thttps://voe.sx/e/fixture')" ]
[ "$(doramasia_catalog mirrors doramasia:dorama:true-beauty s1e1 LAT)" = "$(printf '1230\tLAT\thttps://voe.sx/e/fixture')" ]
html='[{"file_id":1,"video_language":"LAT","sortedEmbeds":[{"servername":"vidhide","link":"lat"}]},{"file_id":2,"video_language":"SUB","sortedEmbeds":[{"servername":"streamwish","link":"sub"}]}]'
ANI_CLI_PELISPLUS_LANGUAGE=SUB
[ "$(pelisplus_encrypted_mirror_link "$html" streamwish)" = "$(printf 'SUB\tsub')" ]
if pelisplus_encrypted_mirror_link "$html" vidhide > "$task_tmp/no-sub"; then exit 1; fi
ANI_CLI_PELISPLUS_LANGUAGE=ESP
if pelisplus_encrypted_mirror_link "$html" vidhide > "$task_tmp/no-esp" 2>/dev/null; then exit 1; fi
direct_html="<div class=\"SelectLangDisp\"><li data-lang=\"0\"><img src=\"/static/lang/LAT.png\"></li><li data-lang=\"1\"><img src=\"/static/lang/SUB.png\"></li></div><div class=\"OptionsLangDisp\"><li onclick=\"playServerVast('https://vidhide.test/lat');\" data-lang=\"0\"><img src=\"/static/lockers/vidhide.png\"></li><li onclick=\"playServerVast('https://streamwish.test/sub');\" data-lang=\"1\"><img src=\"/static/lockers/streamwish.png\"></li></div>"
[ "$(pelisplus_direct_mirrors "$direct_html" | tail -n1)" = "$(printf 'streamwish\tSUB\thttps://streamwish.test/sub')" ]
printf 'Doramasia catalogues, language filtering and strict PelisPlus SUB passed.\n'
