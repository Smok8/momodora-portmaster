# Momodora: Reverie Under the Moonlight — PortMaster v2.8 (BYOF)

Metroidvania de Bombservice (2016), español del juego. **El zip no lleva
el juego**: necesitas tu copia de Steam (app 428550).

> Estado: v2.7 **confirmada en la RG40XX H de Smok** (Knulli):
> controles bien, música perfecta y, poniendo en el menú **calidad
> gráfica baja** con la resolución **x2** (imagen completa en panel
> 640×480), **funciona muy bien**. En calidad alta iba a ~15-16 fps:
> era eso lo que se nos escapaba, no solo box86. v2.8 deja esos
> valores **por defecto** (calidad baja + zoom entero según panel).
> Smok probó también calidad media y confirmó que **tiene que ser
> en baja**: es el defecto final de la v2.8, publicable.
>
> Las v1.x (gmloader) no pueden funcionar: Windows y Linux son YYC,
> el `game.unx` no lleva bytecode (CODE/VARI/FUNC vacíos, probado con
> QEMU+gdb). Esta v2.x ejecuta el runner Linux i386 original con
> **box86 + WestonPack32** (patrón SteamWorld Dig).

## Qué bajar de Steam

Depot **Linux 428552** (el Windows 428551 no sirve aquí):

1. Win+R → `steam://open/console`
2. `download_depot 428550 428552`
3. Copia **todo** el contenido de
   `Steam\steamapps\content\app_428550\depot_428552\` a
   `ports/momodora/gamedata/`, suelto: debe quedar
   `gamedata/MomodoraRUtM`, `gamedata/libsteam_api.so` y
   `gamedata/assets/game.unx`. No aplanes `assets/`.

## Instalación

- Completo `momodora-v2.8.zip` → `autoinstall/` (Knulli:
  `/userdata/roms/ports/autoinstall`; ROCKNIX: `/roms/ports/autoinstall`)
  y abrir PortMaster. Reinstalar encima conserva `gamedata/` y `conf/`.
- Parche desde v2.7: descomprimir **encima de `ports/`** (nunca en
  autoinstall). Solo launcher y metadatos; tu `gamedata/` y guardados
  quedan intactos. Ya no hay pantalla de parcheo.
- Requiere runtime **WestonPack** (`weston_pkg_0.2`): PortMaster lo
  descarga solo en el primer arranque si hay red; si no, instálalo desde
  PortMaster → Options → Runtime Manager.

Primer arranque lento (box86 + Weston): dale un minuto.

## Controles (gptokeyb → teclado, etiquetas Nintendo)

Cruceta/stick izquierdo mover · **A** salto/confirmar · **B** esquivar/cancelar ·
**X** ataque · **Y** objeto · **LB** cambiar objeto ·
**RB** ataque a distancia · **L2/R3** mapa (mantener) ·
**Start** menú/pausa (Shift; también L3/Menu) · **Select+Start** salir.
Extra: **R2** también esquiva.
Idioma: elegir español en las opciones.

El menú real del juego es **Shift** desde la v1.01c (Enter era el
antiguo). El mapa es de **mantener** Tab (minimapa sin pausa; el mapa
completo va en el menú): Select es el hotkey de gptokeyb, así que el
mantener fiable es **L2 o R3**. Si remapeaste teclas dentro del juego,
vuelve a los valores por defecto o ajusta `momodora.gptk`.

## Rendimiento y ajustes (archivos vacíos en `ports/momodora/conf/`)

Por defecto v2.8, lo confirmado en RG:

- **Calidad gráfica baja** en `conf/config.ini` (0=baja, 1=media,
  2=alta). En alta el juego iba a ~15-16 fps; en baja va muy bien.
  Media/alta no van bien en esta gama (confirmado en RG); solo para
  probar sin tocar el menú: crear `conf/quality-medium`
  o `conf/quality-high` y relanzar (borrar para volver a baja).
  `conf/quality-keep` no toca la calidad guardada. Ojo: si cambias la
  calidad en el menú del juego, el launcher la vuelve a poner en baja
  en el siguiente arranque salvo que uses estos interruptores.
- **Zoom entero según panel**: la vista nativa es 320×240 y crusty no
  reescala, así que el zoom es el entero que cabe en tu pantalla
  (640×480→x2 exacto, 720×720→x2, 1280×720→x3) con superficie
  Weston/crusty a resolución del panel. Resolución detectada de
  PortMaster (fb0 si falta); forzar otra con `conf/resolution` (`WxH`).
- Vsync del juego off, `vertexbuffermethod=0`, governor CPU/GPU a
  `performance` solo durante el juego (se restaura al salir),
  presentador crusty sin vsync, dynarec box86 CALLRET/SAFEFLAGS=0,
  gl4es tex16/sin mipmaps/batch, log en tmpfs. **Recycle FBO
  prohibido**: con `LIBGL_RECYCLEFBO=1` gl4es crashea en
  `glDeleteFramebuffersEXT` (v2.4 en RG); va forzado a 0.

Si algo va peor, prueba **de uno en uno** (crear el archivo vacío en
`conf/` y relanzar; borrarlo para volver): `perf-off` (zoom fullscreen
tipo v2.3), `zoom-1/2/3/4`, `vsync-on`, `no-batch`, `tex32`,
`mipmap-on`, `highp`, `no-callret`, `safeflags-1`, `vb-1`/`vb-2`,
`crusty-vsync`, `no-governor`, `no-fps`, `log-exfat`. Diagnóstico:
`profile` (CPU/temperatura cada 5 s en el log), `box86-log`,
`audio-log`. Audio: OpenAL directo a `plughw:0,0`; si no se oye,
`audio-hw` y luego `audio-log` y pasa el log.

El launcher reescribe solo `zoom`, `vsync`, calidad y
`vertexbuffermethod` en `conf/config.ini` en cada arranque según estos
interruptores; idioma, teclas y guardados no se tocan. El log vuelca
la sección `[settings]` para confirmar la clave exacta de calidad.

## Si falla

Pasa `ports/momodora/log.txt` completo y di CFW/consola. Guardados y
config quedan en `ports/momodora/conf/`.
