# ani-cli-mx

> Aviso: Películas y series: la reproducción con PelisPlus no funciona actualmente. Estamos trabajando en una solución.

`ani-cli-mx` es un cliente de terminal en español para ver anime, películas, series y doramas.

Este es un proyecto comunitario independiente. No está afiliado, mantenido ni respaldado por ningún otro proyecto o equipo.

El anime conserva su cobertura de proveedores en este orden:

1. AnimeAV1
2. JKAnime
3. AniDB como respaldo en inglés mantenido
4. AnimeX como segundo respaldo en inglés, con varios mirrors

AnimeAV1 prefiere HLS cuando está publicado y, como respaldo, Voe, PDrain, YourUpload y
MP4Upload. Voe requiere Python 3 para decodificar los datos de su reproductor y conserva
el referrer final del embed. Los reproductores con FFmpeg 6 o anterior prefieren el
siguiente mirror porque adelantar o retroceder en HLS AV1 de Zilla falló durante la
validación. Cada mirror seleccionado se comprueba con mpv. Las páginas que solo
ofrecen descarga se omiten durante la reproducción. Consulta la
[auditoría actual de AnimeAV1](docs/animeav1-audit-2026-10-05.md) para ver la
cobertura y el estado de los demás hosts.

JKAnime carga las páginas de episodios bajo demanda en lugar de descargar el catálogo
completo. El selector de episodios permite navegar por páginas, elegir un número de
episodio concreto o el episodio más reciente. Las páginas se guardan en caché durante
cinco minutos; la reproducción siguiente/anterior carga una página adyacente solo
cuando hace falta. Se conservan los episodios decimales y los huecos del catálogo.
Un HTTP 429 pausa las siguientes peticiones a JKAnime durante 65 segundos.

Películas y series usan PelisPlusHD. Los doramas buscan en Doramasia y PelisPlusHD
como fuentes separadas. PelisPlusHD no se usa para anime de forma intencional.
Doramasia requiere Python 3 y admite audio original con subtítulos en español
incrustados mediante Streamtape, VOE, Streamwish y Vidhide.

La versión 3.0 añade una única entrada `Buscar` al menú principal. Abre el submenú
`Anime`, `Películas`, `Series` y `Doramas`, y cada opción abre su propio campo de
búsqueda. Las búsquedas directas deben indicar el tipo de contenido:

```sh
ani-cli-mx --type anime "blue lock"
ani-cli-mx --type movie interstellar
ani-cli-mx --type series -e s1e1 "mythic quest"
ani-cli-mx --type dorama --source doramasia --language SUB -e s1e1 "belleza verdadera"
```

Doramasia actualiza una vez su lista rotativa de hosts después de agotar los mirrors
fallidos. Streamtape tiene preferencia cuando está publicado; VOE y los hosts HLS
empaquetados quedan como respaldo. Se conservan el episodio y el idioma seleccionados.
`--debug` distingue entre enlaces sin el idioma pedido, servidores no compatibles,
comprobaciones de la página del reproductor y fallos al decodificar el video, en lugar
de reportar todos los fallos como un problema de idioma.
Un enlace recién obtenido todavía puede fallar si el host o la CDN rechazan el acceso.

Usa `--language SUB`, `LAT` o `ESP` para doramas, series y películas. Un idioma
indicado de forma explícita se mantiene al probar otros mirrors; si no hay subtítulos
disponibles, se muestra un error visible en lugar de iniciar el audio doblado sin avisar.
`ANI_CLI_DORAMA_LANGUAGE` también define el idioma para ambos proveedores de doramas;
Doramasia usa `SUB` por defecto. Se sigue admitiendo `ANI_CLI_PELISPLUS_LANGUAGE`.

Usa `--debug` para reportar un problema con un proveedor. Muestra los enlaces
resueltos, los referrers, la fuente, el idioma y la URL seleccionada sin abrir un
reproductor:

```sh
ani-cli-mx --debug --type series -e s5e2 "elementary"
```

Para reproducir desde PelisPlusHD, el resolvedor sigue y conserva la cadena completa:
página del contenido → Embed69 → prueba de trabajo SHA-256 opcional y descifrado
AES-256-CBC → host compatible con Vidhide → desempaquetado local de P.A.C.K.E.R. →
playlist HLS maestra/variante. Las páginas de películas usan actualmente la ruta
cifrada de Embed69; las series y los doramas exponen directamente los embeds de los
servidores. La selección de Vidhide/P.A.C.K.E.R. y de HLS es común a los tres tipos.
El resolvedor nunca ejecuta el JavaScript del proveedor y pasa a mpv el referrer final
del embed.

Las páginas de mirrors de PelisPlusHD, los manifiestos HLS y las comprobaciones de
video tienen un límite de 45 segundos por defecto. Si la petición a un mirror falla,
se pasa al siguiente sin repetir la misma petición de 45 segundos. Las peticiones de
búsqueda y de catálogo mantienen sus límites más cortos. Esto corrige el tiempo de
espera agotado reportado en Elementary, temporada 7, episodio 2.
`ANI_CLI_PELISPLUS_RESOLVER_TIMEOUT` y `ANI_CLI_PELISPLUS_PROBE_TIMEOUT` cambian estos
límites; se siguen respetando `ANI_CLI_RESOLVER_TIMEOUT` y `ANI_CLI_PROBE_TIMEOUT`
cuando se configuran explícitamente.

El selector de episodios incluye `Elegir un capítulo aleatorio` para anime, series y
doramas. Elige una entrada real del catálogo, conserva los episodios decimales y los
identificadores de temporada/episodio, y evita repetir de inmediato el episodio actual
cuando hay otro disponible. JKAnime elige una página aleatoria del catálogo y después
un episodio, cargando como mucho una página adicional si hace falta; no descarga la
serie completa. Todas las páginas tienen la misma probabilidad, así que los episodios
de páginas más cortas no tienen exactamente la misma probabilidad que los de páginas
más largas.

El menú de reproducción ofrece `Activar modo aleatorio`: cada vez que termina un
episodio, elige otro episodio aleatorio del catálogo y lo carga en la misma ventana de
mpv gestionada. La reproducción aleatoria automática y la reproducción continua en
orden son excluyentes; activar una reemplaza a la otra. Desactivar el modo activo
vuelve a la reproducción manual. Siguiente/Anterior siguen respetando el orden del
catálogo. Las películas no incluyen ninguno de los dos modos.

`Elegir calidad de video` aparece solo en la reproducción persistente con mpv
gestionado cuando la fuente PelisPlusHD/Vidhide activa ofrece al menos dos
resoluciones distintas y explícitas que pasan las comprobaciones de decodificación.
Las variantes que fallan se excluyen; otras fuentes y reproductores no compatibles no
ofrecen esta acción. La selección se vuelve a comprobar antes de cargarla, conserva la
posición y el estado de pausa, y mantiene las cabeceras/referrer del enlace elegido.
Si esa comprobación falla, el video actual sigue reproduciéndose. Las resoluciones se
muestran tal como se reportan, incluido 1076p cuando aparece. Las comprobaciones de
alternativas se guardan en caché por episodio y pueden retrasar la primera apertura
del menú mientras continúa la reproducción. Que una comprobación inicial funcione no
garantiza que la calidad siga disponible después. Consulta la
[auditoría de calidad](docs/quality-random-audit-2026-10-10.md).

## Índice

- [Instalación](#instalación)
- [Actualización](#actualización)
- [Desinstalación](#desinstalación)
- [Dependencias](#dependencias)
  - [Dependencias opcionales](#dependencias-opcionales)
  - [Ani-Skip](#ani-skip)
- [Uso](#uso)
- [Preguntas frecuentes](#preguntas-frecuentes)
- [Documentación](#documentación)
- [Importante](#importante)

## Instalación

Elige el método que corresponda a tu sistema.

<details>
<summary>Distribuciones basadas en Arch</summary>

Paquete estable: `ani-cli-mx`

Comando tras instalar: `ani-cli-mx`

```sh
yay -S ani-cli-mx
paru -S ani-cli-mx
```

Paquete de desarrollo: `ani-cli-mx-git`

Comando tras instalar: `ani-cli-mx-git`

```sh
yay -S ani-cli-mx-git
paru -S ani-cli-mx-git
```

`ani-cli-mx-git` es la versión de desarrollo, separada de la estable.

</details>

<details>
<summary>Distribuciones basadas en Ubuntu</summary>

Comando tras instalar: `ani-cli-mx`

Agrega el PPA e instala:

```sh
sudo add-apt-repository ppa:gilded30/ani-cli-mx
sudo apt update
sudo apt install ani-cli-mx
```

Paquetes opcionales:

- `aria2`
- `yt-dlp`
- `vlc`
- `ffmpeg`

</details>

<details>
<summary>Windows</summary>

Git for Windows aporta el entorno de shell, mientras que mpv, fzf y ani-cli-mx se
ejecutan como aplicaciones de Windows.

Copia y ejecuta estos comandos uno por uno en PowerShell.

1. Permite los scripts locales de PowerShell para tu usuario:

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

2. Instala Scoop si todavía no lo tienes:

```powershell
Invoke-RestMethod -Uri https://get.scoop.sh | Invoke-Expression
```

3. Instala Git:

```powershell
scoop install git
```

Git debe instalarse antes de agregar buckets, porque los buckets de Scoop son
repositorios Git.

4. Agrega el bucket `extras`:

```powershell
scoop bucket add extras
```

5. Agrega el bucket de ani-cli-mx:

```powershell
scoop bucket add ani-cli-mx https://github.com/Gildedboy/ani-cli-mx
```

6. Instala ani-cli-mx:

```powershell
scoop install ani-cli-mx
```

El paquete instala curl, grep, sed, OpenSSL, fzf, Python 3 y mpv como dependencias
declaradas. Git for Windows aporta el entorno Bash. Se recomienda Windows Terminal;
ejecuta ani-cli-mx desde PowerShell o desde su perfil de Git Bash:

```powershell
ani-cli-mx -t anime "blue lock"
```

Herramientas opcionales de descarga y reproductor alternativo:

```powershell
scoop install aria2 ffmpeg yt-dlp
```

```powershell
scoop install vlc
```

El lanzador de PowerShell para Windows localiza Git for Windows de forma explícita y
controla la sesión de consola, así que `Ctrl-C` cierra ani-cli-mx directamente en
lugar de mostrar la confirmación de cmd.exe
`Desea terminar el trabajo por lotes (S/N)?`.

La ventana independiente de Git Bash usa Mintty y puede no funcionar bien con fzf.
Si quieres una terminal Bash, es preferible usar un perfil de Git Bash dentro de
Windows Terminal.

</details>

<details>
<summary>macOS</summary>

Comando tras instalar: `ani-cli-mx`

Instala [Homebrew](https://brew.sh) si todavía no lo tienes y luego ejecuta:

```sh
brew tap gildedboy/ani-cli-mx https://github.com/Gildedboy/ani-cli-mx
brew trust gildedboy/ani-cli-mx
brew install ani-cli-mx && brew install --cask iina
```

*¿Por qué IINA y no mpv? Es un reemplazo directo de mpv para macOS, se integra bien
con la interfaz del sistema, funciona muy bien en Apple Silicon y es de código
abierto.*

`brew trust` es necesario porque el tap no es oficial de Homebrew. La fórmula
instala mpv, fzf, ffmpeg, yt-dlp y las versiones GNU de `sed`, `grep`, `timeout` y
`mktemp` que usa ani-cli-mx, sin reemplazar las herramientas del sistema.

ani-cli-mx usa IINA si está instalado y, si no, mpv. El modo continuo y la ventana
persistente solo funcionan con mpv; para usar mpv aunque tengas IINA, define
`ANI_CLI_PLAYER=mpv`.

</details>

<details>
<summary>Ejecutar desde el repositorio clonado</summary>

Comando: `./ani-cli-mx`

```sh
git clone https://github.com/Gildedboy/ani-cli-mx.git
cd ani-cli-mx
./ani-cli-mx
```

</details>

<details>
<summary>Instalación manual</summary>

Comando tras instalar: `ani-cli-mx`

Para todo el sistema:

```sh
git clone https://github.com/Gildedboy/ani-cli-mx.git
cd ani-cli-mx
sudo install -Dm755 ani-cli-mx-core /usr/local/libexec/ani-cli-mx
sudo install -Dm755 ani-cli-mx /usr/local/bin/ani-cli-mx
sudo install -Dm644 ani-cli-mx.1 /usr/local/share/man/man1/ani-cli-mx.1
```

Solo para tu usuario:

```sh
git clone https://github.com/Gildedboy/ani-cli-mx.git
cd ani-cli-mx
install -Dm755 ani-cli-mx-core "$HOME/.local/libexec/ani-cli-mx"
install -Dm755 ani-cli-mx "$HOME/.local/bin/ani-cli-mx"
install -Dm644 ani-cli-mx.1 "$HOME/.local/share/man/man1/ani-cli-mx.1"
```

</details>

## Actualización

<details>
<summary>Distribuciones basadas en Arch</summary>

```sh
yay -Syu ani-cli-mx
paru -Syu ani-cli-mx
```

Para el paquete de desarrollo:

```sh
yay -Syu ani-cli-mx-git
paru -Syu ani-cli-mx-git
```

</details>

<details>
<summary>Distribuciones basadas en Ubuntu</summary>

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

En una instalación de Windows gestionada por Scoop, `ani-cli-mx -U` delega la
actualización en Scoop.

</details>

<details>
<summary>macOS</summary>

```sh
brew update
brew upgrade ani-cli-mx
```

</details>

<details>
<summary>Instalación manual</summary>

En instalaciones manuales, vuelve a descargar los cambios del repositorio y reinstala
los archivos:

Para todo el sistema:

```sh
git pull
sudo install -Dm755 ani-cli-mx-core /usr/local/libexec/ani-cli-mx
sudo install -Dm755 ani-cli-mx /usr/local/bin/ani-cli-mx
sudo install -Dm644 ani-cli-mx.1 /usr/local/share/man/man1/ani-cli-mx.1
hash -r
```

Solo para tu usuario:

```sh
git pull
install -Dm755 ani-cli-mx-core "$HOME/.local/libexec/ani-cli-mx"
install -Dm755 ani-cli-mx "$HOME/.local/bin/ani-cli-mx"
install -Dm644 ani-cli-mx.1 "$HOME/.local/share/man/man1/ani-cli-mx.1"
hash -r
```

Si quieres que `ani-cli-mx -U` funcione en una instalación manual, define
`ANI_CLI_UPDATE_URL` con la URL del script sin procesar (raw) de este proyecto:

```sh
export ANI_CLI_UPDATE_URL="https://raw.githubusercontent.com/Gildedboy/ani-cli-mx/main/ani-cli-mx-core"
```

Ejemplo:

```sh
ANI_CLI_UPDATE_URL=https://raw.githubusercontent.com/Gildedboy/ani-cli-mx/main/ani-cli-mx-core ani-cli-mx -U
```

`ani-cli-mx -U` es solo para instalaciones manuales.

</details>

## Desinstalación

<details>
<summary>Distribuciones basadas en Arch</summary>

Paquete estable:

```sh
yay -Rns ani-cli-mx
paru -Rns ani-cli-mx
```

Paquete de desarrollo:

```sh
yay -Rns ani-cli-mx-git
paru -Rns ani-cli-mx-git
```

</details>

<details>
<summary>Distribuciones basadas en Ubuntu</summary>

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

Para quitar también el registro del bucket:

```powershell
scoop bucket rm ani-cli-mx
```

Si estas aplicaciones se instalaron solo para ani-cli-mx y nada más las usa,
también puedes eliminarlas:

```powershell
scoop uninstall mpv fzf curl grep sed
```

Elimina las herramientas opcionales de descarga o VLC solo si las instalaste
específicamente para ani-cli-mx:

```powershell
scoop uninstall aria2 ffmpeg yt-dlp vlc
```

También puedes quitar el bucket `extras` si ninguna otra aplicación instalada lo
usa:

```powershell
scoop bucket rm extras
```

Si instalaste Scoop exclusivamente para ani-cli-mx, su desinstalador completo
elimina Scoop y todas las aplicaciones que gestiona:

```powershell
scoop uninstall scoop
```

El historial se guarda en `%LOCALAPPDATA%\ani-cli-mx`. Scoop no elimina esos datos de
usuario automáticamente. Bórralos solo si ya no necesitas el historial de
reproducción:

```powershell
Remove-Item -Recurse -Force "$env:LOCALAPPDATA\ani-cli-mx"
```

</details>

<details>
<summary>macOS</summary>

```sh
brew uninstall ani-cli-mx
brew untap gildedboy/ani-cli-mx
```

Limpieza opcional del historial:

```sh
rm -rf "${XDG_STATE_HOME:-$HOME/.local/state}/ani-cli-mx"
```

</details>

<details>
<summary>Instalación manual</summary>

Para todo el sistema:

```sh
sudo rm -f /usr/local/bin/ani-cli-mx
sudo rm -f /usr/local/libexec/ani-cli-mx
sudo rm -f /usr/local/share/man/man1/ani-cli-mx.1
hash -r
```

Solo para tu usuario:

```sh
rm -f "$HOME/.local/bin/ani-cli-mx"
rm -f "$HOME/.local/libexec/ani-cli-mx"
rm -f "$HOME/.local/share/man/man1/ani-cli-mx.1"
hash -r
```

Limpieza opcional del historial:

```sh
rm -rf "${XDG_STATE_HOME:-$HOME/.local/state}/ani-cli-mx"
```

Comprueba si queda otro comando `ani-cli-mx` antes en tu `PATH`:

```sh
command -v -a ani-cli-mx
```

</details>

## Dependencias

Obligatorias:

- `curl`
- `sed`
- `grep`
- `fzf`
- un reproductor compatible, normalmente `mpv`

Notas por plataforma:

- en Windows, Git for Windows aporta Bash y las utilidades POSIX necesarias
- en Windows, el directorio de historial por defecto es `%LOCALAPPDATA%\ani-cli-mx`
- en macOS, la instalación con Homebrew aporta las versiones GNU de `sed`, `grep`, `timeout` y `mktemp`
- `iina` se admite como reproductor en macOS
- `vlc` se admite con `--vlc`

### Dependencias opcionales

- `curl-impersonate` (`curl_chrome116` o un wrapper compatible) para buscar y reproducir desde AniDB; actualmente AniDB rechaza el `curl` normal mediante Cloudflare
- `aria2c` para descargar archivos directos
- `yt-dlp` para cubrir más extractores y gestionar descargas
- `ffmpeg` como respaldo para descargar m3u8
- `patch` para la autoactualización con `-U`
- `ani-skip` para saltar las intros

### Ani-Skip

`ani-skip` es opcional y por ahora solo resulta útil con `mpv`.

Proyecto: <https://github.com/synacktraa/ani-skip>

Si no se detecta el salto de intro de un título, prueba con `--skip-title <título>`.

## Uso

Si instalaste el paquete de desarrollo actual de AUR, reemplaza `ani-cli-mx` por `ani-cli-mx-git` en los ejemplos siguientes.

Buscar de forma interactiva:

```sh
ani-cli-mx
```

Reproducir una serie concreta:

```sh
ani-cli-mx -t anime "blue lock"
```

Reproducir un rango:

```sh
ani-cli-mx -t anime -e 5-6 "blue lock"
```

Reproducir doblado si está disponible:

```sh
ani-cli-mx -t anime --dub "one piece"
```

Usar directamente la fuente en inglés mantenida (requiere `curl-impersonate`):

```sh
ani-cli-mx -t anime --source anidb "one piece"
```

`ANI_CLI_ANIDB_CURL` puede apuntar a un ejecutable compatible de curl-impersonate cuando su nombre de instalación no coincide con ninguno de los wrappers detectados.

Usar AnimeX directamente (basta con el `curl` normal):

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

Las búsquedas automáticas agrupan el selector en resultados `[ESPAÑOL]` contiguos, seguidos de los resultados `[ENGLISH]` de AniDB y AnimeX.

Por defecto, ani-cli-mx sigue usando la fuente en español elegida durante el resto de la sesión y vuelve a la búsqueda normal de fuentes si deja de producir enlaces válidos:

```sh
ani-cli-mx -t anime "one piece"
```

El modo rápido empieza a reproducir desde la primera fuente en español que produzca un enlace válido y reproducible, en lugar de esperar a que terminen de comprobarse todas las fuentes.

Cuando un anime ya está en el historial, el selector de episodios marca con `*` el último episodio visto y muestra la leyenda en el prompt:

```text
Selecciona episodio (* ultimo visto):
1
2
3 *
4
```

Usar el comportamiento clásico anterior de búsqueda de fuentes:

```sh
ani-cli-mx -t anime --classic "one piece"
```

Iniciar en modo de reproducción continua:

```sh
ani-cli-mx -t anime --continuous "one piece"
```

La reproducción interactiva con mpv separado (detached) reutiliza un único proceso y ventana del reproductor para Siguiente, Anterior, Repetir y la selección de episodios. Cada episodio elegido reemplaza el contenido de esa ventana, así que la pantalla completa, el estado maximizado, la geometría de la ventana y el volumen se mantienen sin cambios. Al salir de los controles de reproducción de ani-cli-mx se cierra esta ventana de mpv gestionada. `--no-detach`, `--exit-after-play`, los rangos de episodios y `--skip` mantienen el comportamiento de procesos separados que esos modos requieren.

La reproducción con mpv gestionado mantiene controles contextuales. El contenido por episodios ofrece Siguiente episodio, Episodio anterior, Repetir, selección de episodio y modo continuo; las películas omiten los controles de episodios y de modo continuo y ofrecen Repetir película. Buscar otro contenido vuelve al submenú de tipo de contenido. Descargar episodio actual aparece solo cuando el proveedor de reproducción resuelto es JKAnime o AnimeX, los proveedores verificados con el descargador actual. Cuando el modo continuo carga otro episodio, el encabezado del menú se actualiza sin que la salida del proveedor se escriba encima del selector. La acción redundante de cerrar el reproductor anterior se oculta mientras haya una ventana persistente de mpv activa; los flujos de respaldo con reproductores separados la conservan. Para contenido por episodios, la ventana de mpv también ofrece controles directos: `Shift+N` carga el siguiente episodio, `Shift+P` carga el anterior, `Shift+R` repite y `Shift+A` activa o desactiva el modo continuo.

Ejecutar `ani-cli-mx` sin un título abre un menú principal con Buscar, Continuar viendo y Salir. Buscar pregunta primero por Anime, Películas, Series o Doramas y luego abre el campo de búsqueda correspondiente. Los resultados de anime siguen separados por proveedor; las películas y series se etiquetan como PelisPlusHD, mientras que los doramas indican Doramasia o PelisPlusHD. Los resultados de búsqueda y los menús de episodios incluyen las acciones Buscar de nuevo, Volver a resultados, Volver al inicio y Salir.

Continuar viendo depende del proveedor y se ordena por lo visto más recientemente. Recupera el tipo de contenido a partir del ID guardado con prefijo de proveedor, incluidas las películas, series y doramas de PelisPlusHD y los doramas de Doramasia. Al elegir contenido por episodios se abre su lista de episodios y se marca con `*` el último visto; las películas pasan directamente a la reproducción. En fzf, `Esc` regresa un nivel de menú y `Ctrl-C` cierra toda la aplicación. Las búsquedas directas por título se saltan el menú principal solo cuando se indica `-t/--type`.

Los selectores de la terminal usan un diseño de fzf compacto y con bordes. Define `ANI_CLI_EXTERNAL_MENU=1` o usa `--rofi` para seguir usando rofi.

Reiniciar el reproductor en lugar de reutilizar su ventana al abrir otro episodio desde el menú de reproducción:

```sh
ani-cli-mx -t anime --close-previous "one piece"
```

También puedes cambiar este comportamiento desde el menú de reproducción con `activar_cerrar_reproductor_anterior` o `desactivar_cerrar_reproductor_anterior`.

Descargar episodios:

```sh
ani-cli-mx -t anime -d -e 1-3 "cyberpunk edgerunners"
```

El menú de reproducción incluye `descargar_episodio_actual` solo cuando la
reproducción se resolvió mediante JKAnime o AnimeX. Las herramientas de descarga que
falten se instalan con el gestor de paquetes disponible en el sistema. Por defecto,
las descargas se guardan en la carpeta Downloads/Descargas del usuario.

Hay más opciones disponibles en:

- `ani-cli-mx --help`

## Preguntas frecuentes

¿Hay un paquete oficial en AUR?

- Sí. Las versiones estables usan `ani-cli-mx`; las de desarrollo usan `ani-cli-mx-git`.

¿Se admiten las distribuciones basadas en Ubuntu?

- Sí. Agrega el PPA indicado arriba e instala con `sudo apt install ani-cli-mx`.

¿Se admite Windows?

- Sí. Instala el paquete oficial de Scoop. Git for Windows aporta Bash, pero la
  reproducción y todas las dependencias se ejecutan directamente en Windows.

¿Se admite macOS?

- Sí. Instálalo con Homebrew usando el tap del proyecto (ver [Instalación](#instalación)).

¿Por qué `ani-cli-mx-git` en lugar de `ani-cli-mx` en Arch?

- `ani-cli-mx-git` sigue la rama de desarrollo. Las versiones estables usan `ani-cli-mx`.

¿Puedo elegir otro reproductor?

- Sí. Usa `--vlc` o define `ANI_CLI_PLAYER`.

¿Puedo cambiar el directorio de descargas?

- Sí. Define `ANI_CLI_DOWNLOAD_DIR`.

¿Puedo cambiar el idioma de los subtítulos o desactivarlos?

- La mayoría de las fuentes en español, incluidas las entradas de PelisPlusHD etiquetadas como `SUB`, llevan los subtítulos incrustados en el video. Cuando AnimeX ofrece pistas de subtítulos externas, ani-cli-mx las carga todas en mpv automáticamente; luego puedes usar los controles de subtítulos normales de mpv para cambiarlos, mostrarlos u ocultarlos. Ocasionalmente un proveedor puede etiquetar mal una subida concreta; se observó Backrooms (2026) sin subtítulos visibles pese a tener la etiqueta `SUB`.

¿Puedo cambiar el idioma del doblaje?

- No. El proyecto solo cambia entre la disponibilidad subtitulada y la doblada.

¿Puedo cambiar la fuente manualmente?

- Sí. El modo rápido está activo por defecto, así que ani-cli-mx sigue usando la fuente que elijas para los siguientes episodios de la misma sesión. Usa `--classic`, `--slow` o `--no-fast` para la búsqueda de fuentes anterior, episodio por episodio. También puedes influir en la búsqueda o la información con `--source`.

¿Puedo ajustar la resolución?

- Sí. Usa `-q`, por ejemplo `ani-cli-mx -t anime -q 1080 "blue lock"`.

¿Cómo descargo?

- Usa `-d` o elige `descargar_episodio_actual` en el menú de reproducción. Los
  archivos se descargan en Downloads/Descargas salvo que definas `ANI_CLI_DOWNLOAD_DIR`.

¿Cómo descargo en bloque?

- Usa `-d -e inicio-fin`, por ejemplo `ani-cli-mx -t anime "one piece" -d -e 1-1000`.

## Documentación

- [CONTRIBUTING.md](./CONTRIBUTING.md)
- [hacking.md](./hacking.md)
- [disclaimer.md](./disclaimer.md)

## Importante

Este proyecto accede a sitios web públicos para descubrir, transmitir y descargar anime, películas, series, doramas y otro contenido indexado. Los desarrolladores de esta aplicación no tienen ninguna relación con estos proveedores de contenido. Esta aplicación no aloja ningún contenido y está pensada solo para uso educativo y personal. Úsala bajo tu propio riesgo y respeta las leyes aplicables en tu jurisdicción.

[Lee el aviso legal completo](./disclaimer.md)
