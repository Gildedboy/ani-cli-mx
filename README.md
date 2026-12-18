# ani-cli-mx

> Aviso: Películas y series: la reproducción con PelisPlus no funciona actualmente. Estamos trabajando en una solución.

`ani-cli-mx` is a Spanish-first terminal client for anime, películas, series y doramas.

This is an independent community project. It is not affiliated with, maintained by, or endorsed by any other project or team.

Anime keeps its existing provider coverage in this order:

1. AnimeAV1
2. JKAnime
3. AniDB as the maintained English fallback
4. AnimeX as the second English fallback, with multiple mirrors

AnimeAV1 prefers HLS when published, then Voe, PDrain, YourUpload, and MP4Upload as a
fallback. Voe requires Python 3 to decode its player data and preserves the
final embed referrer. Players using FFmpeg 6 or older prefer the next mirror
because seeking Zilla AV1 HLS failed in validation. Every selected mirror is checked with mpv. Download-only
pages are skipped during playback. See the
[current AnimeAV1 audit](docs/animeav1-audit-2026-10-05.md) for coverage and
the status of the other hosts.

JKAnime loads episode pages on demand instead of fetching the complete catalog.
The episode picker supports page navigation, a specific episode number, and the
latest episode. Pages are cached for five minutes; next/previous playback loads
an adjacent page only when needed. Decimal episodes and catalog gaps are preserved.
An HTTP 429 pauses further JKAnime requests for 65 seconds.

Películas and series use PelisPlusHD. Doramas search Doramasia and PelisPlusHD
as separate sources. PelisPlusHD is deliberately not used for anime.
Doramasia requires Python 3 and supports original audio with embedded Spanish
subtitles through Streamtape, VOE, Streamwish and Vidhide.

Version 3.0 adds a single `Buscar` entry to the home menu. It opens the
`Anime`, `Películas`, `Series`, and `Doramas` submenu, and each choice opens its
own search input. Direct searches must identify the content type:

```sh
ani-cli-mx --type anime "blue lock"
ani-cli-mx --type movie interstellar
ani-cli-mx --type series -e s1e1 "mythic quest"
ani-cli-mx --type dorama --source doramasia --language SUB -e s1e1 "belleza verdadera"
```

Doramasia refreshes its rotating host list once after exhausting failed mirrors.
Streamtape is preferred when published; VOE and packed HLS hosts remain fallbacks. It preserves the selected episode and language. `--debug` distinguishes
missing-language links, unsupported servers, player-page checks and failed
video decoding instead of reporting every failure as a language problem.
A fresh link can still fail when the host or CDN rejects access.

Use `--language SUB`, `LAT`, or `ESP` for doramas, series and movies. An explicit
language stays selected while trying other mirrors; unavailable subtitles cause
a visible failure instead of silently starting dubbed audio.
`ANI_CLI_DORAMA_LANGUAGE` also sets the language for both dorama providers;
Doramasia defaults to `SUB`. The existing `ANI_CLI_PELISPLUS_LANGUAGE` is supported.

Use `--debug` to report a provider problem. It prints the resolved links,
referrers, source, language, and selected URL without opening a player:

```sh
ani-cli-mx --debug --type series -e s5e2 "elementary"
```

For PelisPlusHD playback, the resolver follows and preserves the complete
chain: content page → Embed69 → optional SHA-256 proof-of-work and AES-256-CBC
decryption → Vidhide-compatible host → local P.A.C.K.E.R. unpacking → HLS
master/variant playlist. Movie pages currently use the encrypted Embed69 path;
series and doramas expose server embeds directly. Vidhide/P.A.C.K.E.R. and HLS
selection are shared by all three types. The resolver never evaluates the
provider's JavaScript and carries the final embed referrer into mpv.

PelisPlusHD mirror pages, HLS manifests, and video probes allow 45 seconds by
default. A failed mirror request moves to the next mirror without repeating
the same 45-second request. Search and catalog requests keep their shorter
limits. This fixes the timeout reported for Elementary season 7, episode 2.
`ANI_CLI_PELISPLUS_RESOLVER_TIMEOUT` and `ANI_CLI_PELISPLUS_PROBE_TIMEOUT`
override these limits; explicitly configured `ANI_CLI_RESOLVER_TIMEOUT` and
`ANI_CLI_PROBE_TIMEOUT` remain respected.

The episode picker includes `Elegir un capítulo aleatorio` for anime,
series and doramas. It selects a real catalog entry, preserves decimal and
season/episode tokens, and avoids immediately repeating the current episode
when another is available. JKAnime picks a random catalog page and then an
episode, loading at most one additional page if necessary; it does not fetch
the complete series. Pages are selected equally, so episodes on shorter pages
do not have exactly the same probability as episodes on longer pages.

The playback menu offers `Activar modo aleatorio`: each time an episode ends,
it chooses another random catalog episode and loads it in the same managed mpv
window. Random autoplay and ordered continuous playback are mutually exclusive;
activating one replaces the other. Disabling the active mode returns to manual
playback. Next/Previous still follow catalog order. Movies omit both modes.

`Elegir calidad de video` appears only in managed, persistent mpv playback
when the active PelisPlusHD/Vidhide source exposes at least two distinct,
explicit resolutions that pass decoding checks. Failed variants are excluded;
other sources and unsupported players do not offer this action. A selection
is checked again before loading, retains position and pause state, and carries
the chosen link's headers/referrer. If that check fails, the current video
keeps playing. Resolutions are shown as reported, including 1076p when present.
Alternative checks are cached per episode and may delay the first menu opening
while playback continues. A successful startup probe does not guarantee future
availability. See the [quality audit](docs/quality-random-audit-2026-10-10.md).

## Table of Contents

- [Install](#install)
- [Update](#update)
- [Uninstall](#uninstall)
- [Dependencies](#dependencies)
  - [Optional Dependencies](#optional-dependencies)
  - [Ani-Skip](#ani-skip)
- [Usage](#usage)
- [FAQ](#faq)
- [Docs](#docs)
- [Important](#important)

## Install

Choose the distro path that already works for you.

<details>
<summary>Arch-Based Distros</summary>

Stable package: `ani-cli-mx`

Command after install: `ani-cli-mx`

```sh
yay -S ani-cli-mx
paru -S ani-cli-mx
```

Development package: `ani-cli-mx-git`

Command after install: `ani-cli-mx-git`

```sh
yay -S ani-cli-mx-git
paru -S ani-cli-mx-git
```

`ani-cli-mx-git` is the separate development version.

</details>

<details>
<summary>Ubuntu-Based Distros</summary>

Command after install: `ani-cli-mx`

Add the PPA and install:

```sh
sudo add-apt-repository ppa:gilded30/ani-cli-mx
sudo apt update
sudo apt install ani-cli-mx
```

Optional packages:

- `aria2`
- `yt-dlp`
- `vlc`
- `ffmpeg`

</details>

<details>
<summary>Windows</summary>

Git for Windows provides the shell runtime, while mpv, fzf, and ani-cli-mx run
as Windows applications.

Copy and run these commands one at a time in PowerShell.

1. Allow local PowerShell scripts for your user:

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

2. Install Scoop if it is not already available:

```powershell
Invoke-RestMethod -Uri https://get.scoop.sh | Invoke-Expression
```

3. Install Git:

```powershell
scoop install git
```

Git must be installed before adding buckets because Scoop buckets are Git
repositories.

4. Add the `extras` bucket:

```powershell
scoop bucket add extras
```

5. Add the ani-cli-mx bucket:

```powershell
scoop bucket add ani-cli-mx https://github.com/Gildedboy/ani-cli-mx
```

6. Install ani-cli-mx:

```powershell
scoop install ani-cli-mx
```

The package installs curl, grep, sed, OpenSSL, fzf, Python 3, and mpv as declared
runtime dependencies. Git for Windows supplies the Bash runtime. Windows
Terminal is recommended; run ani-cli-mx from PowerShell or from its Git Bash profile:

```powershell
ani-cli-mx -t anime "blue lock"
```

Optional download and alternate-player tools:

```powershell
scoop install aria2 ffmpeg yt-dlp
```

```powershell
scoop install vlc
```

The Windows PowerShell launcher resolves Git for Windows explicitly and owns
the console session so `Ctrl-C` exits ani-cli-mx directly instead of showing cmd.exe's
`Desea terminar el trabajo por lotes (S/N)?` confirmation.

The standalone Git Bash window uses Mintty and may not interact correctly with
fzf. Prefer a Git Bash profile hosted by Windows Terminal when you want a Bash
prompt.

</details>

<details>
<summary>Run From Clone</summary>

Command: `./ani-cli-mx`

```sh
git clone https://github.com/Gildedboy/ani-cli-mx.git
cd ani-cli-mx
./ani-cli-mx
```

</details>

<details>
<summary>Manual Install</summary>

Command after install: `ani-cli-mx`

System-wide:

```sh
git clone https://github.com/Gildedboy/ani-cli-mx.git
cd ani-cli-mx
sudo install -Dm755 ani-cli-mx-core /usr/local/libexec/ani-cli-mx
sudo install -Dm755 ani-cli-mx /usr/local/bin/ani-cli-mx
sudo install -Dm644 ani-cli-mx.1 /usr/local/share/man/man1/ani-cli-mx.1
```

User-local:

```sh
git clone https://github.com/Gildedboy/ani-cli-mx.git
cd ani-cli-mx
install -Dm755 ani-cli-mx-core "$HOME/.local/libexec/ani-cli-mx"
install -Dm755 ani-cli-mx "$HOME/.local/bin/ani-cli-mx"
install -Dm644 ani-cli-mx.1 "$HOME/.local/share/man/man1/ani-cli-mx.1"
```

</details>

## Update

<details>
<summary>Arch-Based Distros</summary>

```sh
yay -Syu ani-cli-mx
paru -Syu ani-cli-mx
```

For the development package:

```sh
yay -Syu ani-cli-mx-git
paru -Syu ani-cli-mx-git
```

</details>

<details>
<summary>Ubuntu-Based Distros</summary>

```sh
sudo apt update
sudo apt upgrade ani-cli-mx
```

</details>

<details>
<summary>Windows</summary>

```powershell
scoop update
```

```powershell
scoop update ani-cli-mx
```

`ani-cli-mx -U` delegates to Scoop for a Scoop-managed Windows installation.

</details>

<details>
<summary>Manual Install</summary>

For manual installs, pull the repo again and reinstall the files:

System-wide:

```sh
git pull
sudo install -Dm755 ani-cli-mx-core /usr/local/libexec/ani-cli-mx
sudo install -Dm755 ani-cli-mx /usr/local/bin/ani-cli-mx
sudo install -Dm644 ani-cli-mx.1 /usr/local/share/man/man1/ani-cli-mx.1
hash -r
```

User-local:

```sh
git pull
install -Dm755 ani-cli-mx-core "$HOME/.local/libexec/ani-cli-mx"
install -Dm755 ani-cli-mx "$HOME/.local/bin/ani-cli-mx"
install -Dm644 ani-cli-mx.1 "$HOME/.local/share/man/man1/ani-cli-mx.1"
hash -r
```

If you want `ani-cli-mx -U` to work for a manual install, set `ANI_CLI_UPDATE_URL` to this project's raw script URL:

```sh
export ANI_CLI_UPDATE_URL="https://raw.githubusercontent.com/Gildedboy/ani-cli-mx/main/ani-cli-mx-core"
```

Example:

```sh
ANI_CLI_UPDATE_URL=https://raw.githubusercontent.com/Gildedboy/ani-cli-mx/main/ani-cli-mx-core ani-cli-mx -U
```

`ani-cli-mx -U` is only for manual installs.

</details>

## Uninstall

<details>
<summary>Arch-Based Distros</summary>

Stable package:

```sh
yay -Rns ani-cli-mx
paru -Rns ani-cli-mx
```

Development package:

```sh
yay -Rns ani-cli-mx-git
paru -Rns ani-cli-mx-git
```

</details>

<details>
<summary>Ubuntu-Based Distros</summary>

```sh
sudo apt remove ani-cli-mx
sudo add-apt-repository --remove ppa:gilded30/ani-cli-mx
sudo apt update
```

</details>

<details>
<summary>Windows</summary>

```powershell
scoop uninstall ani-cli-mx
```

To remove the bucket registration as well:

```powershell
scoop bucket rm ani-cli-mx
```

If these applications were installed only for ani-cli-mx and are not used by
anything else, they can also be removed:

```powershell
scoop uninstall mpv fzf curl grep sed
```

Remove optional download tools or VLC only if you installed them specifically
for ani-cli-mx:

```powershell
scoop uninstall aria2 ffmpeg yt-dlp vlc
```

The `extras` bucket may also be removed when no other installed application
uses it:

```powershell
scoop bucket rm extras
```

If Scoop itself was installed exclusively for ani-cli-mx, Scoop's complete
uninstaller removes Scoop and every application it manages:

```powershell
scoop uninstall scoop
```

History is stored under `%LOCALAPPDATA%\ani-cli-mx`. Scoop does not remove that
user data automatically. Remove it only if the watch history is no longer
needed:

```powershell
Remove-Item -Recurse -Force "$env:LOCALAPPDATA\ani-cli-mx"
```

</details>

<details>
<summary>Manual Install</summary>

System-wide:

```sh
sudo rm -f /usr/local/bin/ani-cli-mx
sudo rm -f /usr/local/libexec/ani-cli-mx
sudo rm -f /usr/local/share/man/man1/ani-cli-mx.1
hash -r
```

User-local:

```sh
rm -f "$HOME/.local/bin/ani-cli-mx"
rm -f "$HOME/.local/libexec/ani-cli-mx"
rm -f "$HOME/.local/share/man/man1/ani-cli-mx.1"
hash -r
```

Optional history cleanup:

```sh
rm -rf "${XDG_STATE_HOME:-$HOME/.local/state}/ani-cli-mx"
```

Check whether another `ani-cli-mx` command is still earlier in your `PATH`:

```sh
command -v -a ani-cli-mx
```

</details>

## Dependencies

Required:

- `curl`
- `sed`
- `grep`
- `fzf`
- a supported player, usually `mpv`

Platform notes:

- on Windows, Git for Windows supplies Bash and the required POSIX utilities
- on Windows, the default history directory is `%LOCALAPPDATA%\ani-cli-mx`
- `iina` is supported as a macOS player path
- `vlc` is supported with `--vlc`
### Optional Dependencies

- `curl-impersonate` (`curl_chrome116` or a compatible wrapper) for AniDB search and playback; AniDB currently rejects regular `curl` through Cloudflare
- `aria2c` for direct-file download support
- `yt-dlp` for additional extractor coverage and download handling
- `ffmpeg` as the m3u8 download fallback
- `patch` for self-update via `-U`
- `ani-skip` for intro skipping

### Ani-Skip

`ani-skip` is optional and currently only useful with `mpv`.

Project: <https://github.com/synacktraa/ani-skip>

If skip detection misses a title, try `--skip-title <title>`.

## Usage

If you installed from the current AUR development package, replace `ani-cli-mx` in the examples below with `ani-cli-mx-git`.

Search interactively:

```sh
ani-cli-mx
```

Play a specific show:

```sh
ani-cli-mx -t anime "blue lock"
```

Play a range:

```sh
ani-cli-mx -t anime -e 5-6 "blue lock"
```

Play dubbed if available:

```sh
ani-cli-mx -t anime --dub "one piece"
```

Use the maintained English source directly (requires `curl-impersonate`):

```sh
ani-cli-mx -t anime --source anidb "one piece"
```

`ANI_CLI_ANIDB_CURL` can point to a compatible curl-impersonate executable when its installed name is not one of the detected wrappers.

Use AnimeX directly (regular `curl` is sufficient):

```sh
ani-cli-mx -t anime --source animex "baki"
```

AnimeX publica los servidores disponibles por episodio. ani-cli-mx consulta esa
lista, prueba los mirrors en el orden recibido y continúa con otro servidor si
el primero está caído o entrega una playlist que mpv no puede reproducir. Los
servidores MegaPlay se dejan como último recurso por sus límites de reproducción.
Las cabeceras requeridas por cada servidor, incluido `Origin` y `User-Agent`, se
conservan durante la validación y la reproducción.
Yuki/MegaPlay empaqueta segmentos MPEG-TS detrás de una cabecera PNG que mpv no
reconoce. Para ese espejo, Python 3 inicia un servidor temporal en `127.0.0.1`
que quita la cabecera y entrega el video a mpv. Se cierra al salir de ani-cli-mx.

Automatic searches group the selector into contiguous `[ESPAÑOL]` results followed by `[ENGLISH]` results from AniDB and AnimeX.

By default, ani-cli-mx keeps using the chosen Spanish source for the rest of the session, falling back to the normal source search if it stops producing valid links:

```sh
ani-cli-mx -t anime "one piece"
```

Fast mode starts playback from the first Spanish source that produces a valid playable link, instead of waiting for every source to finish checking.

When an anime already exists in history, the episode selector marks the last watched episode with `*` and shows the legend in the prompt:

```text
Selecciona episodio (* ultimo visto):
1
2
3 *
4
```

Use the previous classic source search behavior:

```sh
ani-cli-mx -t anime --classic "one piece"
```

Start in continuous playback mode:

```sh
ani-cli-mx -t anime --continuous "one piece"
```

Detached interactive mpv playback reuses one player process and window for Next, Previous, Repeat, and episode selection. Each selected episode replaces the media in that window, so fullscreen, maximized state, window geometry, and volume remain unchanged naturally. Leaving the ani-cli-mx playback controls closes this managed mpv window. `--no-detach`, `--exit-after-play`, episode ranges, and `--skip` retain the separate-process behavior required by those modes.

Managed mpv playback keeps contextual controls. Episodic content offers Next Episode, Previous Episode, Repeat, episode selection, and continuous mode; movies omit episodic and continuous controls and offer Repeat Movie. Search Another Content returns to the media-type submenu. Download Current Episode appears only when the resolved playback provider is JKAnime or AnimeX, the providers verified to support the current downloader. When continuous mode loads another episode, the menu header updates without provider output being written over the selector. The redundant close-previous action is hidden while one persistent mpv window is active; fallback separate-player flows retain it. For episodic content, the mpv window also provides direct controls: `Shift+N` loads the next episode, `Shift+P` loads the previous episode, `Shift+R` replays, and `Shift+A` toggles continuous mode.

Running `ani-cli-mx` without a title opens a home menu with Buscar, Continue Watching, and Exit. Buscar first asks for Anime, Películas, Series, or Doramas, then opens the matching search input. Anime results remain provider-separated; movies and series are labeled PelisPlusHD, while doramas identify Doramasia or PelisPlusHD. Search results and episode menus include Search Again, Back, Main Menu, and Exit actions.

Continue Watching is provider-specific and ordered by most recently watched. It restores the media type from the stored provider-prefixed ID, including PelisPlusHD movies, series, and doramas, plus Doramasia doramas. Selecting episodic content opens its episode list and marks the last watched episode with `*`; movies go directly to playback. In fzf, `Esc` returns one menu level and `Ctrl-C` exits the complete application. Direct title queries bypass the home menu only when `-t/--type` is present.

The terminal selectors use a bordered, compact fzf layout. Set `ANI_CLI_EXTERNAL_MENU=1` or use `--rofi` to keep using rofi instead.

Restart the tracked player instead of reusing its window when opening another episode from the playback menu:

```sh
ani-cli-mx -t anime --close-previous "one piece"
```

You can also toggle this behavior from the playback menu with `activar_cerrar_reproductor_anterior` or `desactivar_cerrar_reproductor_anterior`.

Download episodes:

```sh
ani-cli-mx -t anime -d -e 1-3 "cyberpunk edgerunners"
```

The playback menu includes `descargar_episodio_actual` only for playback
resolved through JKAnime or AnimeX. Missing download tools are installed with
the available system package manager. Downloads go to the user's
Downloads/Descargas folder by default.

More options are available in:

- `ani-cli-mx --help`

## FAQ

Is there an official AUR package right now?

- Yes. Stable releases use `ani-cli-mx`; development builds use `ani-cli-mx-git`.

Are Ubuntu-based distros supported right now?

- Yes. Add the PPA above, then install with `sudo apt install ani-cli-mx`.

Is Windows supported right now?

- Yes. Install the official Scoop package. Git for Windows supplies Bash, but
  playback and every dependency run directly on Windows.

Why `ani-cli-mx-git` instead of `ani-cli-mx` for Arch packaging?

- `ani-cli-mx-git` follows the development branch. Stable releases use `ani-cli-mx`.

Can I choose a different player?

- Yes. Use `--vlc` or set `ANI_CLI_PLAYER`.

Can I change the download directory?

- Yes. Set `ANI_CLI_DOWNLOAD_DIR`.

Can I change subtitle language or turn subtitles off?

- Most Spanish sources—including PelisPlusHD entries labeled `SUB`—bake subtitles into the video. When AnimeX supplies external caption tracks, ani-cli-mx loads all of them into mpv automatically; mpv's normal subtitle controls can then switch, show, or hide them. A provider can occasionally mislabel an individual upload; Backrooms (2026) was observed without visible subtitles despite its `SUB` label.

Can I change dub language?

- No. The project only switches between subbed and dubbed availability.

Can I change media source manually?

- Yes. Fast mode is the default, so ani-cli-mx keeps using the source you choose for later episodes in the same session. Use `--classic`, `--slow`, or `--no-fast` for the previous per-episode source search. You can also influence search/info with `--source`.

Can I adjust resolution?

- Yes. Use `-q`, for example `ani-cli-mx -t anime -q 1080 "blue lock"`.

How can I download?

- Use `-d` or choose `descargar_episodio_actual` from the playback menu. Files
  download into Downloads/Descargas unless `ANI_CLI_DOWNLOAD_DIR` is set.

How can I bulk download?

- Use `-d -e start-end`, for example `ani-cli-mx -t anime "one piece" -d -e 1-1000`.

## Docs

- [CONTRIBUTING.md](./CONTRIBUTING.md)
- [hacking.md](./hacking.md)
- [disclaimer.md](./disclaimer.md)

## Important

This project accesses public-facing websites for discovery, streaming, and downloading of anime, películas, series, doramas, and other indexed media. The developer(s) of this application have no affiliation with these content providers. This application hosts zero content and is intended for educational and personal use only. Use at your own risk and follow the laws that apply in your jurisdiction.

[Read the Full Disclaimer](./disclaimer.md)
