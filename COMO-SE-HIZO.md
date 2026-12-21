# Cómo se hizo — Momodora: Reverie Under the Moonlight PortMaster v1

## El juego y la licencia

- Momodora: Reverie Under the Moonlight (Bombservice/rdein, 2016),
  metroidvania, **GameMaker Studio 1.4**, español de España, mando
  completo, ~200 MB instalados (depot Windows 75,30 MiB).
- Comercial (Steam app 428550; Smok lo compró por 1,99 el 20-12-2026):
  port **BYOF**, el zip no lleva datos del juego. Depots SteamDB:
  Windows 428551, Linux 428552 (79,41 MiB), macOS 428553.
- No está en el catálogo PortMaster (verificado en la tanda metroidvania
  del listado, 20-12-2026, 1.606 ports).
- AUS quedó aparcado el mismo día (franjas laterales por pulir) y Smok
  pidió Momodora primero.

## Ruta técnica

GameMaker no exporta a ARM Linux: la ruta PortMaster es **GMLoaderNext**
(JohnnyOnFlame), que carga el runner Android oficial (`libyoyo.so`) en ARM
Linux. Para GMS 1.4 toca **`gmloadernext.armhf`** (ARMv7; el binario
aarch64 solo vale para GameMaker ≥2.2.1) con wrapper `.port` de librerías
ARMv7 a juego. Fuente: wiki oficial
https://portmaster.games/contribute/porting/engines/gamemaker-studio/

Plantilla: el port oficial **Risk of Rain (2013)** del catálogo
(armhf, GMS 1.4, `riskofrain.zip` release 2024-12-07_0044,
SHA del catálogo md5 según ports.json), del que se reutilizan
`gmloadernext.armhf`, `libs.armhf/` (libcrypto/libzip), `lib/armeabi-v7a/`,
licencias, `text_viewer` y el wrapper `.port` (solo `libyoyo.so`, sin
assets de ningún juego). Launcher y patchscript adaptados de ese port.

## Lo que decide si funciona (pendiente de confirmar)

1. **Bytecode (VM) vs YYC**: solo VM es portable. Se confirma con
   UndertaleModTool sobre `data.win` (avisa si es YYC) o, como pista
   rápida, por tamaños: `data.win` grande = VM. Aún no tenemos el archivo.
2. **Versión exacta de GMS 1.4** (Data > General Info en UTMT): el
   `libyoyo.so` del wrapper debe casar con ella; el de Risk of Rain es de
   la misma familia 1.4 pero no está verificado contra Momodora.
3. Texturas: si Mali se queja de páginas grandes tocaría
   NewTextureRepacker / dump con gmtoolkit+dotnet (ruta nueva; en armhf
   no hay runtime gmtoolkit en el catálogo, por eso v1 va sin él).
4. Audio: audiogroups externos se empaquetan en el `.port`; si la RAM de
   1 GB aprieta, comprimir con GMTools.

## Primer arranque (patchscript)

Sin xdelta (no hay checksum verificado de `data.win`): conversión
genérica `data.win`→`game.droid` (copia), empaquetado de assets externos
(audiogroups/ogg/ini) en `momodora.port`, y log completo en
`patchlog.txt` con lista, tamaños y md5/sha256 del data file para
diagnosticar VM/YYC y versión. Si falta `data.win`, borra el patchlog
para reintentar tras copiar los archivos.

## Empaquetado

Layout estándar: `Momodora.sh` + `momodora/` (cover/screenshot PNG
640×480 en raíz y dentro de la carpeta, `gameinfo.xml` →
`./momodora/cover.png` con releasedate/players/descripción, `port.json`
esquema v4 con `exp:false`, arch armhf, cero symlinks, ejecutables en el
zip). `gmloader.json`: save_dir `gamedata`, apk_path `momodora.port`,
mando nativo activado, force_platform os_windows. `.gptk` vacío (mando
nativo; ayuda a depurar y da Select+Start para salir).

## Verificación y pendiente

Verificado: JSON válidos, `bash -n` launcher/patchscript, layout simulado,
`unzip -t`, cero symlinks, bits ejecutables, sin datos del juego en el zip.
**Sin probar en RG** (no hay data.win todavía): arranque, runtime, audio,
mando, rendimiento y guardados los confirma la consola de Smok.

## Corrección 20-12-2026: Windows es YYC, Linux es VM (v1.1)

Smok bajó el depot Windows 428551: carpetas `language/`, `music/`,
`scripts/`, `CleanMem.dll`, `D3DX9_43.dll`, `steam_api.dll` y
`MomodoraRUtM.exe` de 36.864 KB, **sin `data.win`**. Es decir, build
**YYC**: el código GML va compilado a nativo dentro del exe y la ruta
GMLoaderNext con datos Windows queda muerta, como avisa la wiki de
PortMaster (YYC solo portable si es Android; Windows/macOS, nada que
hacer).

El depot **Linux 428552 sí sirve**, y es la ruta buena, no un apaño:
SteamDB (manifest 3617925404351171291, 79,41 MiB, 48 archivos) muestra
runner `MomodoraRUtM` de 15,75 MiB sin extensión, `assets/game.unx` de
26,21 MiB, 25 `.oggx` (36,76 MiB, música), 12 `.msf` (idiomas), 2 `.ini`,
`libsteam_api.so` y scripts `.sh`. Un log público del build Linux lo
confirma: "YoYo Games Linux Runner V1.3", `RunnerLoadGame() -
assets/game.unx`, "IFF wad found" — o sea, runner x86_64/i386 genérico +
**bytecode VM** en `game.unx`, el equivalente Linux de `data.win`/
`game.droid` (mismo formato WAD; la wiki de PortMaster lista `game.unx`
como data file válido para UndertaleModTool, y hay launchers de ports
que renombran `game.unx` a `game.droid` igual que `data.win`).

Cambios v1.1:

- Instrucciones: bajar el depot Linux (`download_depot 428550 428552`) y
  copiar todo a `gamedata/` conservando `assets/` dentro.
- `patchscript`: busca `gamedata/assets/game.unx` (también acepta
  `game.unx`/`data.win` en raíz), lo copia a `gamedata/game.droid` y
  empaqueta el resto de `assets/` en la raíz `assets/` de
  `momodora.port`, excluyendo runner x86, `.so` y `.sh`. Probado
  simulado en host con estructura Linux falsa: convierte, empaqueta solo
  externos y deja `game.droid` en su sitio.
- `gmloader.json`: `force_platform` pasa a `os_linux` (los datos son del
  build Linux; el código puede ramificar por `os_type`).
- `port.json`: nombre `momodora-v1.1.zip` e instrucciones al depot Linux.

Rutas descartadas:

- **box86/box64 con el runner Linux x86**: posible en teoría (precedente
  Shovel Knight/Freedom Planet con box86 + gl4es, y la guía GMS dice que
  un YYC Linux podría ir por box86/64), pero aquí el runner es i386
  (libcurl de 32 bits, `CURL_OPENSSL_3`), pide GLX/OpenGL de escritorio
  y X11 — en Knulli fbdev eso es gl4es + WestonPack + libs i386, mucho
  más frágil y pesado para 1 GB que GMLoaderNext armhf, que ya es la
  ruta estándar de los ports GMS 1.4 (Risk of Rain, Undertale...). Solo
  como plan B si el wrapper `libyoyo.so` no casa con el runtime.
- **YYC Windows con Wine/box64**: no, sin data file no hay nada que
  cargar y Wine en H700/1 GB no es viable.

Riesgos que quedan, sin prometer nada: versión exacta de GMS 1.4 del
`game.unx` frente al `libyoyo.so` heredado de Risk of Rain (se confirma
con el primer log en RG o con UndertaleModTool sobre el `game.unx`
real), extensiones nativas (CleanMem/Steam: en Linux solo
`libsteam_api.so`, que GMLoaderNext ignora), texturas grandes en Mali y
RAM con la música `.oggx` sin comprimir. Rendimiento esperado si
arranca: juego 2D 640×480-ish de 2016, debería ir sobrado en la gama
1 GB; el requisito oficial Linux de 2 GB es de escritorio, no medido en
RG.

## v1.2 — segfault tras SCPT (20-12-2026)

Primera prueba real en RG (Knulli): el patcher convirtió bien
(`game.unx` 27.480.950 bytes, md5 `61895ccd113ed59338ccfbaa74d501a0`,
música `.oggx` e idiomas `.msf` empaquetados), GL Mali OK, chunks
GEN8→PATH cargados y **segfault 139 justo tras `Process Chunk: SCPT`**.
En el log también: `Failed to stat file 'lib/armeabi-v7a/libopenal.so'`
y hooks de audio fallidos.

Diagnóstico: la plantilla Risk of Rain traía `libyoyo.so` de
GMS 1.4.9999 (4.772.484 bytes, bytecode 16, runner r32908) **sin**
`libopenal.so`. Momodora salió en marzo de 2016, época GMS 1.4.1763
(bytecode 15); el formato SCPT cambió entre bytecode 15 y 16 y el
runner nuevo revienta cargando scripts del formato viejo. EXTN viene
vacío (4 bytes): CleanMem/Steam no son extensiones del WAD, así que
no explican un crash tan temprano; AGRP también vacío (la música va
externa en `.oggx`, ya empaquetada).

Arreglo v1.2: wrapper GMS 1.4.1763 (`libyoyo.so` 4.825.664 bytes,
md5 `33150d825bde5b5ff354ea18f7b87141`, el mismo del port AM2R del
catálogo, juego de la misma época) + `libopenal.so` 288.356 bytes en
`momodora.port`. Como el `.port` instalado ya llevaba los assets
empaquetados en el wrapper viejo y `patchlog.txt` impedía re-parchear,
el launcher borra `patchlog.txt` si falta el marcador `.patched-v12`
(que crea el patchscript al terminar), forzando re-empaquetar contra
el wrapper limpio; `gamedata/` y guardados intactos. El patchscript
además copia `options.ini`/`game.ini` junto a `game.droid`, donde el
runner los busca. `force_platform` se queda en `os_linux` (es el
build Linux; cambiar a `os_android` solo si Steam/CleanMem dan
problemas después). Simulado en host con estructura falsa: convierte,
empaqueta assets+libs y crea el marcador, exit 0. Pendiente RG.

## v1.3 — mismo segfault con 1763; bytecode 16 y gmloader original (20-12-2026)

Segunda prueba RG: parcheó de nuevo y segfault idéntico tras
`Process Chunk: SCPT 6088`, ahora con runner 1.4.1763. La teoría
bytecode 15 era errónea: el WAD trae chunk **LANG**, que según la wiki
de UndertaleModTool es nuevo en **bytecode 16** (v15 no lo tiene), y el
depot Linux se actualizó por última vez en octubre de 2021, época
1.4.9999. O sea, el wrapper original de Risk of Rain (1.4.9999,
bytecode 16) era el correcto en versión y aun así crasheaba en SCPT,
con `libopenal.so` ausente como único error previo.

Sospechoso siguiente: el propio **gmloadernext.armhf** (build
2024-12-03) y sus hooks fallidos (`RegisterAndroidKeyEvent`,
`alBufferMarkNeedsFreed`). Los ports GMS 1.4 que funcionan en el
catálogo (AM2R, Xenon Valkyrie) usan el **gmloader original**, no
Next. v1.3 sigue esa ruta: gmloader de AM2R + wrapper bytecode 16
(libyoyo 1.4.9999 de Risk of Rain + libopenal de AM2R), libs
libcrypto/libssl/libzip.so.4 de AM2R, `game.droid` empaquetado
**dentro** de `momodora.port` en `assets/` (como AM2R; antes iba
suelto en gamedata), `GMLOADER_SAVEDIR=gamedata`,
`GMLOADER_PLATFORM=os_linux`, `GMLOADER_DEPTH_DISABLE=1`. El
patchscript además loguea el byte de versión de bytecode de GEN8
(offset 17) para confirmar 16 en el próximo patchlog. Simulado en
host con estructura falsa: convierte, empaqueta assets+game.droid y
crea marcador `.patched-v13`, exit 0. QEMU armhf no viable en host
(sin sysroot armhf/SDL2 32-bit); la prueba real es la RG.

Plan B si v1.3 cae igual: (1) conversión on-device con
UndertaleModCli/gmtoolkit (dump/rewrite del WAD, ruta Deltarune) o
bytecode downgrader 16→15 con wrapper 1763; (2) box86 con el runner
Linux i386 + gl4es/Weston (precedente: Momodora funciona con box86
en uConsole; en H700/Knulli fbdev es frágil y pesado para 1 GB).

## v1.4 (20-12-2026): bytecode 15 confirmado con game.unx de Smok

Inspección local del game.unx (27.480.950 bytes, no redistribuido): GEN8 bytecode version byte = 15, SCPT 507 scripts. Por tanto wrapper correcto es libyoyo 1.4.1763 de AM2R (v1.2) pero con gmloader original (v1.3), no GMLoaderNext ni wrapper bytecode 16. v1.4 combina ambos + libopenal; fuerza re-parcheo con .patched-v14. Sin probar en RG.

## v1.5 (20-12-2026): la v1.4 no re-parcheó en la RG

Log de Smok con v1.4: `Patching process already completed.
Skipping.` y segfault inmediato de `./gmloader momodora.port` (139,
sin salida del runner). Es decir, el `momodora.port` en la consola no
era el parcheado de v1.4: o seguía el de v1.3 (wrapper bytecode 16)
o quedó la plantilla limpia sin `assets/game.droid` empaquetado, y
los marcadores vacíos `.patched-v12/v13/v14` + `patchlog.txt` no
distinguían el estado real.

Arreglo v1.5, solo launcher/patchscript/metadatos (mismo gmloader,
mismo wrapper bytecode 15 1.4.1763 + libopenal que v1.4):

- Marcador único `.patched-version` **con contenido** (`v1.5`); el
  launcher re-parchea si el contenido no coincide, si falta
  `patchlog.txt` o si `momodora.port` no contiene
  `assets/game.droid` (comprobado con `unzip -l`). Loguea marcador y
  estado del `.port` en cada arranque.
- Al forzar, borra `patchlog.txt` y marcadores viejos, **nunca**
  `momodora.port` (lleva la plantilla del wrapper; el zip
  completo/parche trae una limpia) ni `gamedata/`/guardados.
- El patchscript verifica que `assets/game.droid` quedó dentro del
  `.port` antes de sellar el marcador; si no, borra `patchlog.txt`
  para reintentar al siguiente arranque.
- Instrucción manual en README: borrar `patchlog.txt` +
  `.patched-version`/`.patched-v12/v13/v14` en `ports/momodora/` y
  relanzar; no borrar `momodora.port` (si se borra, reinstalar
  parche/completo).

Simulado en host con estructura falsa y estado viejo
(`.patched-v14` + `patchlog.txt` + `.port` limpio sin juego): la
lógica v1.5 detecta `port_has_game=no`, el patchscript empaqueta
`assets/game.droid`+externos, borra el marcador viejo y sella
`.patched-version=v1.5`, exit 0. Sin probar aún en RG: al lanzar
debe verse la pantalla de parcheo otra vez; si cae, `log.txt` +
`patchlog.txt` completos (el log ahora dice marcador y contenido
clave del `.port`).

## Diagnóstico v1.5 (2026-12-20, QEMU armhf + gdb)

Reproducido en QEMU armhf (sysroot jammy, Xvfb+EGL swrast) con el
`game.unx` de Smok: mismo segfault sin log del motor. gdb:
`strlen(NULL)` desde `CScript::LoadFromChunk` en libyoyo
(0x40000000+0x1cefdc). Inspección del WAD: bytecode 15, 507 scripts
en SCPT con entradas solo nombre+id, y chunks CODE/VARI/FUNC
**vacíos**. Es decir, el depot Linux también es YYC: la lógica va
compilada nativa en el runner i386 `MomodoraRUtM`, el WAD solo lleva
datos. gmloader/gmloadernext necesitan bytecode VM en CODE, así que
esta ruta no puede funcionar con ninguna edición Steam conocida
(Windows YYC sin data.win, Linux YYC con game.unx sin CODE).

Launcher/libs/gmloader son idénticos a AM2R; GPTK, permisos exFAT y
env GMLOADER_* no son la causa. Plan B real: box86 + runner Linux
i386 (GLX/X11, frágil en Knulli fbdev 1 GB) o runner custom tipo el
port Vita que genera la lógica desde la copia del usuario. Sin v1.6
hasta decidir ruta con Smok.

## v2.0 (20-12-2026): box86 + WestonPack32, Smok elige seguir

Smok: "Prueba box86 con Momodora, tiene buena pinta y lo he comprado
jaja... vamos a por el para portmaster, creo que tu puedes". Y pregunta
si en Android sería más fácil (evaluación aparte abajo).

### Investigación

- No hay runtime box86 descargable en PortMaster: cada port empaqueta su
  binario armhf (Shovel Knight, Freedom Planet, SteamWorld Dig/Heist).
  box86 necesita userland armhf + driver Mali 32-bit: H700/Knulli vale.
- Shovel Knight/Freedom Planet son SDL2: gl4es directo, sin X11. Momodora
  no: runner GMS 1.4 Linux es X11/GLX puro (log público: XF86VidMode,
  glX 1.4, "YoYo Games Linux Runner V1.3", r32908), OpenAL, libcurl con
  `CURL_OPENSSL_3`, libssl/crypto 1.0, Xrandr/Xxf86vm. Sin SDL.
- Patrón que sí casa: **SteamWorld Dig/Heist** del catálogo (armhf,
  weston_pkg_0.2): `westonwrap32.sh headless noop kiosk crusty_glx_gl4es`
  con box86 dentro, `WRAPPED_LIBRARY_PATH` = libs nativas armhf,
  `BOX86_LD_LIBRARY_PATH` = libs i386 emuladas. WestonPack wiki: Knulli
  y ROCKNIX Mali soportan headless crusty_glx_gl4es.
- box86 envuelve nativas armhf: X11, GL (gl4es de crusty), OpenAL,
  libcurl, ALSA. No envueltas/emuladas i386: libstdc++/libgcc_s (del
  patrón PortMaster) y `libsteam_api.so` del jugador. Steam sin cliente:
  la API falla suave en logs públicos ("API loaded no"); se deja
  `steam_appid.txt` 428550. Riesgo: versión `CURL_OPENSSL_3` contra
  libcurl armhf moderna envuelta; `BOX86_ALLOWMISSINGLIBS=1` y log
  `BOX86_LOG=1` para diagnosticar.
- Precedente directo: Momodora funciona con box86 en uConsole
  ("Works with bundled i386 runtime", foro ClockworkPi) y box86 lista
  juegos GameMaker Linux como compatibles (Undertale, Risk of Rain).
  Eso es en X11 real con libs i386 completas; en Knulli fbdev 1 GB es
  la incógnita: Weston+Xwayland+crusty+box86+runner a la vez.

### Paquete v2.0

- box86 armhf + libstdc++/libgcc_s i386 tomados del port oficial
  SteamWorld Dig (mismo binario que Freedom Planet, CRC idéntico),
  con licencia MIT. OpenAL armhf nativo empaquetado
  (`libs.armhf/libopenal.so.1` + libsndio, sysroot jammy) por si
  /usr/lib32 no lo trae; `ALSOFT_DRIVERS=alsa`.
- Launcher: PORT_32BIT, bind `~/.config/MomodoraRUtM` -> `conf/`
  (guardados), monta weston_pkg_0.2 (runtime_check si falta),
  gptokeyb a teclado (B salto x, A ataque z, Y arco c, X objeto a,
  L/R esquiva shift, Start Enter, Select Esc, Select+Start sale;
  ojo gptk posicional cruzado Nintendo), `CRUSTY_RESOLUTION` 640x480,
  runner con `-game game.unx` desde gamedata. Sin parcheo ya.
- port.json v4, exp:false, runtime weston_pkg_0.2.squashfs, arch/reqs
  armhf. Completo + parche v1.5->v2.0 encima de ports/.
- Verificado host: bash -n, JSON, unzip -t, bits ejecutables en zip,
  cero symlinks, layout. Sin QEMU armhf disponible en este host y sin
  runner del jugador: **sin probar en RG**, primer arranque es la prueba.
  Si cae: log.txt completo (BOX86_LOG=1 deja libs envueltas/emuladas).

### Android (pregunta de Smok)

Sin port oficial Android. GMLoader imposible (YYC). Vías: Winlator/
GameHub con la copia Windows en Retroid (probablemente lo más fácil
para jugar ya, sin construir nada, pero no es un port nuestro ni
publicable como tal), o box86+Wine/Linux en Android (más frágil que
PortMaster). Detalle en el resumen a Smok; no prometer APK.

## v2.1 (20-12-2026): westonwrap parte SDL_GAMECONTROLLERCONFIG

Primera prueba RG de v2.0 (log de Smok): Weston/Xwayland arrancan
bien, pero el comando nunca llega a box86:

```
/tmp/weston/westonwrap.sh: línea 48: Xbox: orden no encontrada
/tmp/weston/westonwrap.sh: línea 49: 19000000010000000100000000010000,Anbernic: orden no encontrada
```

Causa: `westonwrap32.sh` reconstruye el comando que recibe **sin citar
los argumentos** (lo imprime como "Running your command ..." y lo
evalúa tal cual). El launcher pasaba tras westonwrap
`SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"`, cuyo valor lleva
espacios ("Microsoft Xbox 360", "Anbernic RG40XX-H Controller") y un
salto de línea entre mappings: al reconstruir, "Xbox" y la segunda
línea se ejecutan como órdenes y box86 ni arranca. No hay parcheo en
v2.x, correcto: ya no se convierte nada.

Arreglo v2.1: `export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"`
antes de westonwrap y fuera de la lista de argumentos; el comando lo
hereda del entorno intacto. Regla general: tras `westonwrap32.sh` solo
valores sin espacios ni saltos (rutas del port, BOX86_*, HOME valen).
Reproducido en host con un westonwrap falso que evalúa sin citar: la
forma v2.0 da los dos "command not found" exactos del log y la v2.1
ejecuta el stub de box86 con la config completa en el entorno.
De paso `gameinfo.xml` actualizado (seguía diciendo v1.5).
Completo + parche v2.0->v2.1 (solo launcher/README/port.json/
gameinfo) encima de ports/. Sin probar aún en RG: el siguiente paso
real es ver si box86 carga el runner (BOX86_LOG=1 en el log).


## v2.2 (20-12-2026): arrancó en RG, optimización resolución/fps/audio

Smok probó v2.1 en su RG40XX H/Knulli: **arranca**, pero «es como si
la resolución estuviera muy alta y va lento», y el sonido no se oía
(«creo», a re-probar).

### Causa probable de la resolución alta

El launcher ya pasaba `CRUSTY_RESOLUTION=640x480`, pero no fijaba el
tamaño del output headless de Weston. Si Xwayland anuncia una
resolución virtual de escritorio, el runner GMS 1.4 en fullscreen
(`zoom=4` en `config.ini`, 1/2/3 = ventana ×1/×2/×3, 4 = fullscreen
según el soporte oficial) renderiza a ese tamaño y crusty escala a
640×480: fill-rate de Mali/gl4es quemado en píxeles que no se ven.

### Arreglo v2.2

- `WESTON_HEADLESS_WIDTH/HEIGHT` + `CRUSTY_RESOLUTION` a la resolución
  real del panel (640×480): fullscreen renderiza 1:1.
- `config.ini` en `conf/`: el launcher siembra/parchea solo `zoom` y
  `vsync` conservando comillas y resto (idioma/teclas/guardados
  intactos). Defecto zoom=4, vsync=0 (en Linux se reportó slowdown con
  vsync on; crusty/SDL ya presenta sincronizado). Interruptores A/B de
  uno en uno en `conf/`: `zoom-1/2/3/4`, `vsync-on`, `show-fps`
  (`CRUSTY_FPS=1`, fps al log), `box86-callret`, `box86-log`,
  `audio-log`.
- box86: `BOX86_LOG=0` y `BOX86_DLSYM_ERROR=0` (el log de v2.1 costaba
  rendimiento), dynarec `BIGBLOCK=2 FORWARD=256 STRONGMEM=0
  SAFEFLAGS=1 FASTNAN=1 FASTROUND=1`; `CALLRET` solo opt-in (puede
  crashear). gl4es `LIBGL_NOERROR=1`.
- **Controles corregidos**: v2.0/v2.1 mapeaban Z/X/C/Shift, que no son
  las teclas del juego. Las reales por defecto: A saltar/confirmar,
  S atacar/cancelar, D arco, W objeto, Q esquivar, E cambiar objeto,
  Tab mapa, Enter menú. gptk posicional cruzado Nintendo: B etiqueta
  = A (saltar), A = S (atacar), Y = D (arco), X = W (objeto), L = E,
  R/gatillos = Q, L3/R3 = Tab, Start Enter, Select Esc.
- Audio: cadena runner → OpenAL armhf envuelto (`libs.armhf/`, backend
  ALSA dlopen) → ALSA del CFW; música en `assets/music/*.oggx`
  externos del depot. v2.2 siembra `conf/alsoft.conf` (drivers=alsa,
  device=default, editable), pasa `ALSOFT_CONF`/`ALSOFT_LOGLEVEL`
  (3 con `conf/audio-log`), y loguea nº de .oggx y `/proc/asound/cards`
  para distinguir «sin música» de «sin audio». Sin confirmar aún si el
  silencio era volumen/config o backend: re-probar v2.2 y, si sigue,
  log con `audio-log`.

Verificado host: `bash -n`, sed de config.ini con/sin comillas
conservando el resto, JSON, `unzip -t`, ejecutables en zip, cero
symlinks, parche simulado sobre layout v2.1 con gamedata/conf
intactos. Sin probar v2.2 en RG todavía.

## v2.3 (2026-12-20, prueba RG de Smok sobre v2.2)

- Resolución bien en v2.2, pero sin sonido, lento, Select/Start sin
  efecto y A/B al contrario. Log v2.2 (23.261 líneas): OpenAL
  `Could not open playback device 'default': Host is down` y spam de
  errores OpenAL cada frame (Audio_Tick/SOggChannel) escrito al log
  vía tee en exFAT: coste de rendimiento además de silencio.
- Audio: `default` en Knulli apunta a servidor de sonido ausente.
  v2.3 reescribe `conf/alsoft.conf` con `device = plughw:0,0`
  (tarjeta 0 audiocodec según /proc/asound/cards del log),
  `mmap=false`, ALSOFT_LOGLEVEL=2; alternativas `conf/audio-hw`,
  `conf/audio-default`, `conf/audio-custom`. libasound armhf
  empaquetada en libs.armhf por si el CFW no trae /usr/lib32.
- Log: filtro awk que suprime errores OpenAL repetidos tras 20 líneas
  (con resumen al final), para que un fallo de audio no frene el juego.
- FPS: CRUSTY_FPS=1 por defecto en v2.3 (contador crusty en pantalla
  y log), `conf/no-fps` lo apaga.
- Controles: A/B y X/Y intercambiados (A saltar/confirmar, B atacar,
  X arco, Y objeto). Start=Esc (pausa/menú) y Select=Tab (mapa):
  Enter no hace nada en partida. gptokeyb ahora vigila el proceso
  `box86` (el real) para que Select+Start salga.
- Resolución dinámica: DISPLAY_WIDTH/HEIGHT de PortMaster, si faltan
  fb0 virtual_size, 640×480 solo fallback; `conf/resolution` (WxH)
  fuerza una. Weston/crusty usan ese tamaño, nada fijo a 640.
- Sin probar en RG: confirmar sonido menú/partida, FPS en pantalla,
  Start pausa, Select mapa, Select+Start salir y A/B correctos.

## v2.4 (2026-12-20): ~15-16 fps en RG, optimización de rendimiento

Smok probó v2.3: va muy lento, unos 15-16 fps. Sin log nuevo de
esa sesión; se optimiza sobre lo conocido:

- La vista interna del juego es 320×240 (log público Linux:
  `g_WindowWidth=320 g_WindowHeight=240`; zoom 1/2/3 = ×1/×2/×3,
  4 = fullscreen). v2.2/v2.3 iban zoom=4 con superficie Weston/crusty
  640×480: el runner escalaba 320×240→640×480 por GL/gl4es y crusty
  presentaba otro 640×480, doble trabajo de fill-rate en Mali-G31.
  v2.4 por defecto (modo perf): zoom=1 y superficie Weston/crusty
  320×240; crusty/SDL escala una sola vez al panel detectado
  (resolución dinámica v2.3 intacta). Cuarta parte de píxeles en
  gl4es. Reversible: `conf/perf-off` (vuelve a v2.3), `zoom-2`
  (640×480 exacto), `zoom-4`, `render-full`, `render-half`.
- Bug de config: el juego escribe `zoom="4,000000"` con coma decimal
  y el sed de v2.2 solo sustituía el entero, dejando el valor igual.
  v2.4 sustituye la línea entera de zoom/vsync (y
  `vertexbuffermethod` solo si existe `conf/vb-0/1/2`; el soporte
  oficial sugiere probar 0 o 2, por defecto no se toca).
- Governor CPU/GPU a `performance` durante el juego con restauración
  al salir (trap EXIT, guarda valor anterior por nodo cpufreq/devfreq
  que acepte el cambio). `conf/no-governor` lo desactiva. En H700 el
  governor por defecto puede no subir frecuencia con la carga de un
  hilo de box86.
- Dynarec box86: CALLRET=1 (la doc de box86 promete ~+10%, puede
  crashear), SAFEFLAGS=0, FORWARD=512, X87DOUBLE=0, BIGBLOCK=2 y
  STRONGMEM=0 como antes. Reversión: `no-callret`, `safeflags-1`,
  `perf-off`.
- gl4es: LIBGL_FORCE16BITS=1, LIBGL_MIPMAP=3, LIBGL_NOHIGHP=1,
  LIBGL_RECYCLEFBO=1, LIBGL_VSYNC=0, NOERROR como antes.
  LIBGL_BATCH solo opt-in `conf/gl-batch` (lección Frogatto: batch
  puede romper/artefactar, se prueba solo si falta fps).
  Reversión por pieza: `tex32`, `mipmap-on`, `highp`, `no-recyclefbo`.
- Crusty/SDL: SDL_RENDER_VSYNC=0 por defecto en perf (el log v2.2
  mostraba SDL_RENDER_VSYNC=1 puesto por westonwrap; doble espera
  juego+presentador puede cuantizar fps), escala nearest
  (SDL_HINT_RENDER_SCALE_QUALITY=0, pixel art). `conf/crusty-vsync`
  reactiva; `conf/crusty-gles2` opt-in para CRUSTY_GLES=20.
- Log en tmpfs `/tmp/momodora-log.txt` con copia a `log.txt` al salir
  (trap EXIT, filtro anti-spam OpenAL intacto); escribir en exFAT con
  tee costaba fps. `conf/log-exfat` vuelve al directo. OpenAL
  loglevel 1 por defecto (3 con `audio-log`).
- FPS de crusty sigue activado por defecto para medir; `no-fps` apaga.

Sin probar en RG: confirmar fps, que la imagen llena el panel sin
deformar (320×240→640×480 es ×2 exacto en RG40XX; en paneles no 4:3
puede haber barras o estirado, ahí `render-full`/`perf-off`), sonido,
controles y que el governor se restaura. Si crashea, primer sospechoso
CALLRET (`conf/no-callret`), segundo gl4es 16 bits (`conf/tex32`).

## v2.5 (2026-12-20): v2.4 no arrancó, recycle FBO fuera

Log RG de Smok de v2.4: `config.ini zoom=1 render=320x240`,
`recyclefbo=1 callret=1 safeflags=0 tex16=1 mipmap=3 nohighp=1`, y
SIGSEGV en `glDeleteFramebuffersEXT` de gl4es
(`gl4es_glxpass/libGL.so.1`, acceso a 0x8, doble SIGSEGV) justo tras
`7 palettes added to the system from sprite: kaho_palettes` y los
`glReadPixels` de la textura de paletas. Culprit: `LIBGL_RECYCLEFBO=1`
de v2.4 (el runner borra FBOs que gl4es recicla y la tabla interna
queda colgando). Lección: recycle FBO no usar con runners GameMaker
que crean/borran FBOs de paleta; queda forzado a 0 sin opt-in.

v2.5 conserva solo el perf seguro por defecto: render 320×240
(zoom=1, superficie Weston/crusty 320×240, escalado único al panel),
governor performance con restauración, log en tmpfs, crusty sin
vsync y escala nearest, FPS de crusty. Dynarec vuelve a valores
v2.3 (CALLRET=0, SAFEFLAGS=1, FORWARD=256) y gl4es a base v2.3
(tex32, mipmaps, highp): lo agresivo de v2.4 ni llegó a probarse,
así que pasa a opt-in de uno en uno (`conf/box86-callret`,
`safeflags-0`, `forward-512`, `tex16`, `no-mipmap`, `nohighp`,
`gl-batch`) para medir tras confirmar arranque/fps de v2.5.
`conf/perf-off`, `zoom-N`, `render-full/half` y el resto de
interruptores siguen igual; `no-callret`/`safeflags-1`/`tex32`/
`mipmap-on`/`highp` de v2.4 siguen valiendo como reversión.

Sin probar en RG: confirmar que arranca (menú y partida), fps en la
misma zona que v2.3 (~15-16), imagen llenando el panel, sonido y
controles. Si arranca pero sigue lento, opt-ins de uno en uno en el
orden: `tex16`, `no-mipmap`, `box86-callret`, `safeflags-0`.

## v2.6 (2026-12-20): v2.5 arranca pero pequeño y lento

Smok: v2.5 arranca, no escala (se ve pequeño), sigue lento,
Select/Start no abren menú/mapa (sí sale del juego con Select+Start).
El log adjunto era el mismo de v2.4 (cabecera v2.4, recyclefbo=1,
SIGSEGV glDeleteFramebuffersEXT), no de v2.5: sin log nuevo.

- Escala: crusty no reescala. `CRUSTY_RESOLUTION`/`WESTON_HEADLESS_*`
  a 320×240 presenta 320×240 tal cual en el panel 640×480. La
  hipótesis v2.4/v2.5 de «escalado único de crusty» era falsa.
  v2.6: superficie Weston/crusty = panel detectado y zoom entero que
  cabe en el panel (640×480→zoom=2, ventana exacta; 720×720→2;
  1280×720→3). `perf-off` sigue zoom=4 fullscreen.
- Lentitud a 320×240 pequeño descarta fill-rate como cuello: es CPU
  box86 / draw calls gl4es. Los `glReadPixels` 1×1 del log son solo
  al cargar paletas (kaho_palettes), no por frame. v2.6 activa por
  defecto lo que v2.4 no llegó a probar (sin recycle FBO, prohibido):
  CALLRET=1, SAFEFLAGS=0, FORWARD=512, tex16, sin mipmaps, nohighp,
  y `vertexbuffermethod=0` (el juego trae 1, método deprecated más
  lento; 0 es el rápido, 2 el compatible). Reversión de uno en uno:
  `no-callret`, `safeflags-1`, `forward-256`, `tex32`, `mipmap-on`,
  `highp`, `vb-1`/`vb-2`/`vb-keep`. `gl-batch` sigue opt-in.
- Select/Start: Select es el hotkey de gptokeyb (puede tragarse la
  pulsación sola) y Esc no abre el menú del juego. v2.6: Start y
  guide/Menu y L3 = Enter (menú/pausa), Select y R3 = Tab (mapa),
  Select+Start sigue saliendo (mata box86).
- CRUSTY_FPS imprime FPS a consola/log, no en pantalla: por eso no
  se veían. Medir en log.txt tras salir.

## v2.7 (2026-12-20): menú Shift, mapa mantener, perfil

Smok en v2.6: algo mejor pero lento, música perfecta, Start no
abre menú, Select mapa se quita rápido. Pregunta si es tanto juego
para estas consolas pesando poco y si la lentitud es otra cosa.

- Menú: desde la v1.01c (Custom Binds) la tecla de menú por defecto
  es **Shift**; Enter era la anterior. v2.6 mandaba Enter: por eso
  Start no hacía nada. v2.7 Start/guide/L3 = leftshift.
- Mapa: Tab muestra minimapa **mientras se mantiene** (sin pausa;
  mapa completo en el menú). Select es el hotkey de gptokeyb
  (BACK automático), mantenerlo es frágil. v2.7 añade L2=Tab además
  de Select/R3: mantener L2/R3 es el gesto fiable.
- Peso ≠ coste: el zip/datos pesan poco (pixel art 320×240), pero
  es YYC i386: cada frame la lógica compilada se traduce con box86
  (dynarec) en un Cortex-A53, más Weston/Xwayland, crusty presentando
  y gl4es traduciendo OpenGL→GLES. En PC sobra; aquí el presupuesto
  es 16,7 ms/frame a 60 fps en un núcleo ~1,5 GHz compartido.
- Perfil exhaustivo revisado: vsync triple apagado (juego vsync=0,
  LIBGL_VSYNC=0, crusty SDL_RENDER_VSYNC=0 en perf), governor
  performance con restauración, dynarec CALLRET/SAFEFLAGS=0/
  FORWARD=512/BIGBLOCK=2, tex16/sin mipmaps/nohighp, vb=0, log en
  tmpfs, OpenAL directo plughw (música perfecta: audio no es el
  cuello). Sospechosos restantes: (1) CPU box86 pura, (2) draw
  calls pequeños gl4es, (3) espera por vsync/sleep GMS — en Ubuntu
  GMS 1.4 usa sleep margin y un frame que pierde el vsync cae a
  divisores 30/20/15, que encaja con los ~15-16 fps —, (4) Weston/
  crusty compitiendo por CPU.
- v2.7: LIBGL_BATCH=1 por defecto (fusiona glDraw pequeños;
  conf/no-batch revierte), forward-1024 opt-in, y conf/profile:
  muestreador cada 5 s (top, frecuencia, governor, temperatura,
  memoria) + LIBGL_FPS al log. Con eso: box86 ~100% de un núcleo =
  CPU; CPU baja con fps en divisor = espera vsync/sleep.
- El launcher ahora loguea las líneas key/menu/map de config.ini.

## v2.8 (2026-12-20): calidad baja por defecto, final publicable

Smok en v2.7: controles bien; en el menú puso todo al mínimo
(resolución x2, gráficos altos→bajos) y «a x2 tiene que ser para que
se vea completo y a calidad baja funciona muy bien». La lentitud
(~15-16 fps) era en gran parte la **calidad gráfica alta** del juego
(efectos/fog/partículas por gl4es+box86), no solo CPU box86: la
música perfecta ya descartaba el audio. Peso ≠ coste, confirmado.

- v2.8 deja por defecto lo confirmado: calidad gráfica **baja**
  (0=baja, 1=media, 2=alta) y **zoom entero según panel** (ya desde
  v2.6: 640×480→x2 exacto, superficie Weston/crusty = panel).
- Calidad en `conf/config.ini`: la clave exacta no está documentada
  públicamente (solo zoom/vsync/vertexbuffermethod en el soporte
  oficial). El launcher parchea cualquier clave de calidad presente
  (`quality`, `graphicalquality`, `graphicsquality`, `graphicquality`,
  `gfxquality`, `effectquality`, `effectsquality`) y si no hay ninguna
  siembra las tres candidatas principales antes del primer arranque
  (`ini_read_real` ignora las no usadas). El log vuelca la sección
  `[settings]` entera para confirmar la clave real con el próximo log
  de Smok. Interruptores: `quality-medium`, `quality-high`,
  `quality-low`, `quality-keep` (no tocar). Si se cambia en el menú
  del juego, el launcher lo revierte a baja al relanzar salvo
  interruptor: documentado en README.
- Smok probó calidad media y confirmó: «si tiene que ser en
  baja». Defecto final = **calidad baja**; media/alta quedan solo
  como interruptores de prueba, no recomendadas en esta gama.
- Post de Telegram actualizado a **SE PUEDE PUBLICAR** (v2.8 final,
  con captura-momodora.png). README reescrito a v2.8 (el anterior arrastraba texto
  v2.5). port.json/gameinfo a v2.8, `version: 4`, `exp: false`.

- Corrección de controles en la **misma v2.8** (sin subir versión,
  a petición de Smok tras foto de la pantalla de tipo de control
  del juego): el esquema del juego es A=salto, B=esquivar, X=ataque,
  Y=objeto, LB=cambiar objeto, RB=ataque a distancia. En
  `momodora.gptk` (nombres posicionales gptokeyb: a=sur/etiqueta B,
  b=este/A, x=oeste/Y, y=norte/X) queda a=q (esquivar), b=a
  (salto), x=w (objeto), y=s (ataque), l1=e (cambiar), r1=d
  (distancia); Start=leftshift (menú), l2/r3=tab (mapa mantener),
  Select+Start salir. Antes B atacaba, X era arco y R esquivaba.
  Reempaquetados completo v2.8 y parche v2.7→v2.8 (el parche ahora
  incluye también `momodora/momodora.gptk`); README y post
  actualizados. Pendiente de confirmar en RG con este mapeo.

## Android (20-12-2026)

Smok pidió APK BYOF con zip de datos. Evaluación en
`EVALUACION-ANDROID.md`: APK propio no
viable a corto plazo (box86 exige host armhf+glibc, runner X11/GLX,
sin X11 ni ALSA en Android; equivaldría a replicar Winlator). Vía
práctica: Winlator/GameHub con la copia Windows en la Retroid, sin
probar aún. Post de Telegram reescrito con más mimo el mismo día.
