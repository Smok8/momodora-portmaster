#!/bin/bash
# Momodora: Reverie Under the Moonlight - PortMaster BYOF v2.8
# Ruta box86: runner Linux i386 (YYC) del depot Steam 428552, sin gmloader.
# Patron: SteamWorld Dig (box86 armhf + WestonPack32 crusty_glx_gl4es).
XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}
if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi
source $controlfolder/control.txt
export PORT_32BIT="Y"
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls

GAMEDIR=/$directory/ports/momodora
CONFDIR="$GAMEDIR/conf"
mkdir -p "$CONFDIR" "$GAMEDIR/gamedata"
cd "$GAMEDIR"
# v2.4+: log en tmpfs (/tmp) y copia a log.txt al salir; escribir cada
# linea en exFAT con tee cuesta fps si el runner escupe errores.
# conf/log-exfat vuelve al log directo en la SD (util si se congela).
MOMO_LOG_TMP="/tmp/momodora-log.txt"
MOMO_GOV_SAVE="/tmp/momodora-governors.txt"
momo_copy_log() {
  sleep 1
  if [ ! -f "$CONFDIR/log-exfat" ] && [ -f "$MOMO_LOG_TMP" ]; then
    cp "$MOMO_LOG_TMP" "$GAMEDIR/log.txt" 2>/dev/null || true
  fi
}
momo_restore_governors() {
  [ -f "$MOMO_GOV_SAVE" ] || return 0
  while read -r gov_path gov_value; do
    [ -n "$gov_path" ] && [ -n "$gov_value" ] && echo "$gov_value" | $ESUDO tee "$gov_path" >/dev/null 2>&1 || true
  done < "$MOMO_GOV_SAVE"
  rm -f "$MOMO_GOV_SAVE" 2>/dev/null || true
}
trap 'momo_restore_governors; momo_copy_log' EXIT
if [ -f "$CONFDIR/log-exfat" ]; then
  > "$GAMEDIR/log.txt" && exec > >(awk '/OpenAL error|AL Error|SoundHardware::Tick|Audio_Tick|SOggChannel/{n++; if(n<=20)print; next} {print} END{if(n>20)printf "[log] %d lineas repetidas de error OpenAL suprimidas\n", n-20}' | tee "$GAMEDIR/log.txt") 2>&1
else
  > "$MOMO_LOG_TMP" && exec > >(awk '/OpenAL error|AL Error|SoundHardware::Tick|Audio_Tick|SOggChannel/{n++; if(n<=20)print; next} {print} END{if(n>20)printf "[log] %d lineas repetidas de error OpenAL suprimidas\n", n-20}' > "$MOMO_LOG_TMP") 2>&1
fi
echo "=== Momodora v2.8 BYOF box86 ==="
# Resolucion dinamica: PortMaster (DISPLAY_WIDTH/HEIGHT) -> fb0 -> 640x480.
# conf/resolution con "WxH" fuerza una concreta. Nada fijo a 640.
MOMO_RES_SRC="PortMaster"
if [ -f "$CONFDIR/resolution" ]; then
  MOMO_RES=$(tr -d ' \r\n' < "$CONFDIR/resolution")
  DISPLAY_WIDTH=${MOMO_RES%x*}; DISPLAY_HEIGHT=${MOMO_RES#*x}; MOMO_RES_SRC="conf/resolution"
fi
if ! [ "$DISPLAY_WIDTH" -gt 0 ] 2>/dev/null || ! [ "$DISPLAY_HEIGHT" -gt 0 ] 2>/dev/null; then
  MOMO_FB=$(cat /sys/class/graphics/fb0/virtual_size 2>/dev/null)
  DISPLAY_WIDTH=${MOMO_FB%,*}; DISPLAY_HEIGHT=${MOMO_FB#*,}; MOMO_RES_SRC="fb0"
fi
if ! [ "$DISPLAY_WIDTH" -gt 0 ] 2>/dev/null || ! [ "$DISPLAY_HEIGHT" -gt 0 ] 2>/dev/null; then
  DISPLAY_WIDTH=640; DISPLAY_HEIGHT=480; MOMO_RES_SRC="fallback"
fi
export DISPLAY_WIDTH DISPLAY_HEIGHT
echo "CFW_NAME=$CFW_NAME directory=$directory DISPLAY=${DISPLAY_WIDTH}x${DISPLAY_HEIGHT} (fuente: $MOMO_RES_SRC) DEVICE_ARCH=$DEVICE_ARCH"

# Datos del jugador: depot Linux 428552 suelto en gamedata/
if [ ! -f "$GAMEDIR/gamedata/MomodoraRUtM" ] || [ ! -f "$GAMEDIR/gamedata/assets/game.unx" ]; then
  echo "FALTAN LOS DATOS DEL JUEGO: copia TODO el contenido de tu copia de Steam del depot Linux 428552 en ports/momodora/gamedata/ (debe quedar gamedata/MomodoraRUtM y gamedata/assets/game.unx). Ver README."
  ls -la "$GAMEDIR/gamedata" || true
  pm_message "Faltan los datos: copia el depot Linux 428552 de Steam en ports/momodora/gamedata/ y vuelve a lanzar."
  sleep 5
  pm_finish
  exit 1
fi
ls -l "$GAMEDIR/gamedata/MomodoraRUtM" "$GAMEDIR/gamedata/assets/game.unx" "$GAMEDIR/gamedata/libsteam_api.so" 2>/dev/null || true

chmod +x "$GAMEDIR/box86/box86" "$GAMEDIR/gamedata/MomodoraRUtM" 2>/dev/null

# Guardados/config del runner: ~/.config/MomodoraRUtM -> conf/ del port
bind_directories "$HOME/.config/MomodoraRUtM" "$CONFDIR"


# --- Rendimiento v2.4/v2.5 (v2.3 en RG: ~15-16 fps) ---
# v2.4 NO arranco en RG: SIGSEGV en glDeleteFramebuffersEXT de gl4es
# con LIBGL_RECYCLEFBO=1 (log de Smok 2026-12-20, al cargar las
# paletas). v2.5: recycle FBO fuera SIEMPRE (forzado a 0, sin opt-in)
# y por defecto solo perf seguro: render 320x240, governor, log en
# tmpfs y crusty sin vsync. CALLRET, SAFEFLAGS=0, FORWARD=512 y el
# gl4es ligero (tex16/mipmap/nohighp) pasan a opt-in de uno en uno:
# en v2.4 ni llegaron a probarse y no se mezclan con el arreglo.
# Vista interna del juego: 320x240. zoom 1/2/3 = ventana x1/x2/x3,
# 4 = fullscreen. En v2.2/v2.3 zoom=4 + Weston 640x480: el runner
# escalaba 320x240->640x480 por GL/gl4es y crusty presentaba otro
# 640x480. v2.4 por defecto: zoom=1 y superficie Weston/crusty de
# 320x240; crusty/SDL escala una sola vez al panel (cuadruple menos
# fill-rate en gl4es/Mali). La imagen final sigue llenando la pantalla.
# A/B de uno en uno en conf/ (crear vacio y relanzar, borrar=volver):
#   perf-off      vuelve a v2.3 (zoom=4, render a resolucion panel)
#   zoom-1/2/3/4  zoom concreto (render=320*zoom x 240*zoom; 4=panel)
#   render-full   superficie Weston a resolucion panel
#   render-half   superficie 320x240 aunque zoom sea otro
#   vsync-on      vsync del juego (defecto off)
#   vb-0/1/2      vertexbuffermethod del juego (solo si se crea)
#   no-governor   no tocar governor CPU/GPU
#   box86-callret CALLRET opt-in; safeflags-0; forward-512 (opt-in)
#   gl-batch      LIBGL_BATCH=1 (opt-in, puede dar artefactos)
#   tex16/no-mipmap/nohighp  gl4es ligero opt-in, de uno en uno
#   (recycle FBO: prohibido, crashea en glDeleteFramebuffersEXT)
#   crusty-vsync; crusty-gles2
#   log-exfat     log directo en SD; no-fps apaga contador FPS
MOMO_PERF=1
[ -f "$CONFDIR/perf-off" ] && MOMO_PERF=0
# v2.6: crusty NO reescala una superficie 320x240 al panel (v2.5 se
# veia pequeno en RG: CRUSTY_RESOLUTION es la resolucion virtual que
# se presenta tal cual). Superficie = panel y zoom entero que cabe:
# 640x480 -> zoom=2 (ventana 640x480 exacta). perf-off -> zoom=4.
MOMO_ZOOM=4
if [ "$MOMO_PERF" = "1" ]; then
  MOMO_ZOOM=$((DISPLAY_WIDTH / 320))
  MOMO_ZH=$((DISPLAY_HEIGHT / 240))
  [ "$MOMO_ZH" -lt "$MOMO_ZOOM" ] && MOMO_ZOOM=$MOMO_ZH
  [ "$MOMO_ZOOM" -lt 1 ] && MOMO_ZOOM=1
  [ "$MOMO_ZOOM" -gt 3 ] && MOMO_ZOOM=3
fi
MOMO_ZOOM_EXPLICIT=0
for z in 1 2 3 4; do
  if [ -f "$CONFDIR/zoom-$z" ]; then MOMO_ZOOM=$z; MOMO_ZOOM_EXPLICIT=1; fi
done
MOMO_VSYNC=0
[ -f "$CONFDIR/vsync-on" ] && MOMO_VSYNC=1
# Superficie de render (Weston headless + crusty), distinta del panel
if [ -f "$CONFDIR/render-full" ]; then
  MOMO_RENDER_W=$DISPLAY_WIDTH; MOMO_RENDER_H=$DISPLAY_HEIGHT
elif [ -f "$CONFDIR/render-half" ]; then
  MOMO_RENDER_W=320; MOMO_RENDER_H=240
else
  MOMO_RENDER_W=$DISPLAY_WIDTH; MOMO_RENDER_H=$DISPLAY_HEIGHT
fi
# v2.8: Smok confirmo en RG que a zoom x2 (panel
# 640x480, imagen completa) y calidad grafica BAJA el juego funciona
# muy bien (en alta iba ~15-16 fps). Calidad baja por defecto en el
# config; probara calidad media en el menu. Interruptores en conf/:
#   quality-low (defecto) / quality-medium / quality-high
#   quality-keep  no tocar la calidad guardada en config.ini
# La clave exacta de calidad no esta documentada publicamente (solo
# zoom/vsync/vertexbuffermethod): se parchea cualquier clave de
# calidad presente y, si no hay ninguna, se siembran las candidatas
# habituales (ini_read_real ignora las que el juego no use). El log
# vuelca las lineas de calidad/config para confirmar la clave real.
MOMO_QUALITY=0; MOMO_QUALITY_NAME="baja"
[ -f "$CONFDIR/quality-medium" ] && { MOMO_QUALITY=1; MOMO_QUALITY_NAME="media"; }
[ -f "$CONFDIR/quality-high" ] && { MOMO_QUALITY=2; MOMO_QUALITY_NAME="alta"; }
[ -f "$CONFDIR/quality-low" ] && { MOMO_QUALITY=0; MOMO_QUALITY_NAME="baja"; }
MOMO_CFG="$CONFDIR/config.ini"
# v2.6: vb=0 por defecto (metodo rapido; el juego trae 1, deprecated
# y mas lento). conf/vb-1 o vb-2 revierte, vb-keep no toca.
MOMO_VB=0
[ -f "$CONFDIR/vb-keep" ] && MOMO_VB=""
for v in 0 1 2; do [ -f "$CONFDIR/vb-$v" ] && MOMO_VB=$v; done
if [ ! -f "$MOMO_CFG" ]; then
  printf '[settings]\nzoom="%s"\nvsync="%s"\nquality="%s"\ngraphicalquality="%s"\ngraphicsquality="%s"\nvertexbuffermethod="%s"\n' "$MOMO_ZOOM" "$MOMO_VSYNC" "$MOMO_QUALITY" "$MOMO_QUALITY" "$MOMO_QUALITY" "${MOMO_VB:-1}" > "$MOMO_CFG" 2>/dev/null || true
else
  # Solo zoom/vsync (y vertexbuffermethod si vb-N), conservando el resto
  # (idioma, teclas, guardados). Ojo: el juego escribe "4,000000" con
  # coma decimal; hay que sustituir el valor entero, no solo el entero.
  sed -i -E "s/^zoom[[:space:]]*=.*/zoom=\"$MOMO_ZOOM\"/I" "$MOMO_CFG" 2>/dev/null || true
  sed -i -E "s/^vsync[[:space:]]*=.*/vsync=\"$MOMO_VSYNC\"/I" "$MOMO_CFG" 2>/dev/null || true
  grep -qiE '^zoom[[:space:]]*=' "$MOMO_CFG" || printf 'zoom="%s"\n' "$MOMO_ZOOM" >> "$MOMO_CFG"
  grep -qiE '^vsync[[:space:]]*=' "$MOMO_CFG" || printf 'vsync="%s"\n' "$MOMO_VSYNC" >> "$MOMO_CFG"
fi
if [ -n "$MOMO_VB" ]; then
  sed -i -E "s/^vertexbuffermethod[[:space:]]*=.*/vertexbuffermethod=\"$MOMO_VB\"/I" "$MOMO_CFG" 2>/dev/null || true
  grep -qiE '^vertexbuffermethod[[:space:]]*=' "$MOMO_CFG" || printf 'vertexbuffermethod="%s"\n' "$MOMO_VB" >> "$MOMO_CFG"
fi
# Calidad grafica: parchear cualquier clave de calidad presente
# (0=baja, 1=media, 2=alta); si no hay ninguna y no es quality-keep,
# sembrar las candidatas para que el primer arranque ya sea en baja.
if [ ! -f "$CONFDIR/quality-keep" ]; then
  MOMO_QFOUND=0
  for qkey in quality graphicalquality graphicsquality graphicquality gfxquality effectquality effectsquality; do
    if grep -qiE "^${qkey}[[:space:]]*=" "$MOMO_CFG" 2>/dev/null; then
      sed -i -E "s/^${qkey}[[:space:]]*=.*/${qkey}=\"$MOMO_QUALITY\"/I" "$MOMO_CFG" 2>/dev/null || true
      MOMO_QFOUND=1
    fi
  done
  if [ "$MOMO_QFOUND" = "0" ]; then
    printf 'quality="%s"\ngraphicalquality="%s"\ngraphicsquality="%s"\n' "$MOMO_QUALITY" "$MOMO_QUALITY" "$MOMO_QUALITY" >> "$MOMO_CFG" 2>/dev/null || true
  fi
fi
echo "config.ini: zoom=$MOMO_ZOOM vsync=$MOMO_VSYNC calidad=$MOMO_QUALITY_NAME($MOMO_QUALITY) vb=${MOMO_VB:-sin-tocar} perf=$MOMO_PERF render=${MOMO_RENDER_W}x${MOMO_RENDER_H} panel=${DISPLAY_WIDTH}x${DISPLAY_HEIGHT}"
grep -iE '^(zoom|vsync|vertexbuffermethod|quality|graphicalquality|graphicsquality|graphicquality|gfxquality|effectquality|effectsquality)[[:space:]]*=' "$MOMO_CFG" 2>/dev/null || true
echo "config.ini seccion settings (para confirmar clave de calidad):"
sed -n '/^\[settings\]/,/^\[/p' "$MOMO_CFG" 2>/dev/null | head -40 || true
echo "config.ini teclas (menu/mapa):"
grep -iE '(key|menu|map|shift|tab)' "$MOMO_CFG" 2>/dev/null | head -30 || true

# Governor CPU/GPU a performance durante el juego, restaurado al salir
# (trap EXIT). En H700 el governor por defecto puede tardar en subir
# frecuencia con carga de un solo hilo (box86) y capar los fps.
# conf/no-governor lo desactiva. Solo se tocan nodos que existan y
# acepten "performance"; se guarda el valor anterior de cada uno.
if [ "$MOMO_PERF" = "1" ] && [ ! -f "$CONFDIR/no-governor" ]; then
  : > "$MOMO_GOV_SAVE" 2>/dev/null || true
  for gov in /sys/devices/system/cpu/cpufreq/policy*/scaling_governor /sys/class/devfreq/*/governor; do
    [ -f "$gov" ] || continue
    gov_old=$(cat "$gov" 2>/dev/null)
    [ -n "$gov_old" ] && [ "$gov_old" != "performance" ] || continue
    if echo performance | $ESUDO tee "$gov" >/dev/null 2>&1; then
      echo "$gov $gov_old" >> "$MOMO_GOV_SAVE"
      echo "governor: $gov $gov_old -> performance (se restaura al salir)"
    fi
  done
fi

# Steam: sin cliente, la API debe fallar suave; appid ayuda a que no aborte
[ -f "$GAMEDIR/gamedata/steam_appid.txt" ] || echo "428550" > "$GAMEDIR/gamedata/steam_appid.txt" 2>/dev/null || true


# Audio: runner -> OpenAL armhf envuelto por box86 -> ALSA del CFW.
# La musica va en archivos externos assets/music/*.oggx del depot; si
# faltaran, habria efectos pero no musica. Se deja constancia en el log.
echo "musica oggx: $(ls "$GAMEDIR/gamedata/assets/music"/*.oggx 2>/dev/null | wc -l) archivos en gamedata/assets/music/"
ls /proc/asound/cards 2>/dev/null && cat /proc/asound/cards 2>/dev/null || echo "sin /proc/asound/cards"
# alsoft.conf propio en conf/ (editable): backend ALSA explicito.
# conf/audio-log activa el log detallado de OpenAL para diagnosticar.
# v2.3: 'default' en Knulli da "Host is down" (apunta a un servidor de
# sonido que no corre) y OpenAL no abre: sin sonido y spam de errores
# cada frame (23k lineas en el log de Smok, eso tambien frena).
# Directo al hardware: plughw:0,0 (tarjeta 0 audiocodec en RG40XX).
# Alternativas de uno en uno: conf/audio-hw (hw:0,0), conf/audio-default,
# conf/audio-custom (no tocar alsoft.conf, edicion manual).
MOMO_ALSA_DEV="plughw:0,0"
[ -f "$CONFDIR/audio-hw" ] && MOMO_ALSA_DEV="hw:0,0"
[ -f "$CONFDIR/audio-default" ] && MOMO_ALSA_DEV="default"
if [ ! -f "$CONFDIR/audio-custom" ]; then
  printf '[general]\ndrivers = alsa\n[alsa]\ndevice = %s\nmmap = false\n' "$MOMO_ALSA_DEV" > "$CONFDIR/alsoft.conf" 2>/dev/null || true
fi
echo "ALSA device: $MOMO_ALSA_DEV (conf/audio-hw, conf/audio-default, conf/audio-custom)"
MOMO_ALSOFT_LOG=1
[ -f "$CONFDIR/audio-log" ] && MOMO_ALSOFT_LOG=3
echo "OpenAL: ALSOFT_DRIVERS=alsa loglevel=$MOMO_ALSOFT_LOG conf=$CONFDIR/alsoft.conf"

# WestonPack (runtime weston_pkg_0.2, se descarga solo si hay red)
weston_dir=/tmp/weston
$ESUDO mkdir -p "${weston_dir}"
weston_runtime="weston_pkg_0.2"
if [ ! -f "$controlfolder/libs/${weston_runtime}.squashfs" ]; then
  if [ ! -f "$controlfolder/harbourmaster" ]; then
    pm_message "This port requires the latest PortMaster to run, please go to https://portmaster.games/ for more info."
    sleep 5
    exit 1
  fi
  $ESUDO $controlfolder/harbourmaster --quiet --no-check runtime_check "${weston_runtime}.squashfs"
fi
if [[ "$PM_CAN_MOUNT" != "N" ]]; then
  $ESUDO umount "${weston_dir}" 2>/dev/null
fi
$ESUDO mount "$controlfolder/libs/${weston_runtime}.squashfs" "${weston_dir}"
ls "$weston_dir" | head -20

# Mando: gptokeyb mapea a teclado (el runner GMS 1.4 Linux es X11/teclado
# y joystick /dev/input poco fiable); Select+Start sale.
# El proceso real es box86 (MomodoraRUtM va dentro): Select+Start debe
# matar box86, si no el hotkey de salida no encuentra a quien matar.
$GPTOKEYB "box86" -c "$GAMEDIR/momodora.gptk" &
pm_platform_helper "$GAMEDIR/box86/box86"

cd "$GAMEDIR/gamedata"
# OJO westonwrap: reconstruye el comando sin citar argumentos, asi que
# ningun valor con espacios/saltos puede ir tras westonwrap32.sh.
# SDL_GAMECONTROLLERCONFIG lleva "Microsoft Xbox 360" y un salto de
# linea (rompia v2.0: "Xbox: orden no encontrada", box86 ni arrancaba).
# Se exporta en el entorno, que el comando hereda, y no va como argumento.
export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"
# WRAPPED_LIBRARY_PATH = libs NATIVAS armhf que box86 envuelve
# (X11/GLX de WestonPack32, OpenAL empaquetado, /usr/lib32 del CFW).
# BOX86_LD_LIBRARY_PATH = libs i386 emuladas (libstdc++ del port,
# libsteam_api.so del jugador en gamedata/).
# Superficie Weston/crusty = MOMO_RENDER (320x240 en perf v2.4+);
# crusty/SDL escala al panel. DISPLAY_* sigue siendo el panel real.
# v2.3: FPS de crusty ACTIVADO por defecto (contador en pantalla y al
# log cada segundo) para medir la lentitud; conf/no-fps lo apaga.
MOMO_CRUSTY_FPS=1
[ -f "$CONFDIR/no-fps" ] && MOMO_CRUSTY_FPS=0
MOMO_BOX86_LOG=0
[ -f "$CONFDIR/box86-log" ] && MOMO_BOX86_LOG=1
# Dynarec v2.5: valores seguros de v2.3 por defecto (CALLRET=0,
# SAFEFLAGS=1, FORWARD=256). Lo agresivo de v2.4 queda opt-in de uno
# en uno, solo tras confirmar arranque y fps de v2.5:
# conf/box86-callret, conf/safeflags-0, conf/forward-512.
# (conf/no-callret y conf/safeflags-1 de v2.4 siguen valiendo.)
MOMO_CALLRET=1; MOMO_SAFEFLAGS=0; MOMO_FORWARD=512
[ -f "$CONFDIR/box86-callret" ] && MOMO_CALLRET=1
[ -f "$CONFDIR/no-callret" ] && MOMO_CALLRET=0
[ -f "$CONFDIR/safeflags-0" ] && MOMO_SAFEFLAGS=0
[ -f "$CONFDIR/safeflags-1" ] && MOMO_SAFEFLAGS=1
[ -f "$CONFDIR/forward-512" ] && MOMO_FORWARD=512
[ -f "$CONFDIR/forward-256" ] && MOMO_FORWARD=256
[ -f "$CONFDIR/forward-1024" ] && MOMO_FORWARD=1024
# gl4es v2.5: base v2.3 por defecto. Ligero opt-in de uno en uno:
# conf/tex16, conf/no-mipmap, conf/nohighp, conf/gl-batch.
# LIBGL_RECYCLEFBO=0 SIEMPRE: con 1, gl4es crashea en
# glDeleteFramebuffersEXT al cargar paletas (v2.4 en RG). No reactivar.
MOMO_TEX16=1; MOMO_MIPMAP=3; MOMO_NOHIGHP=1; MOMO_RECYCLEFBO=0; MOMO_BATCH=1
[ -f "$CONFDIR/tex16" ] && MOMO_TEX16=1
[ -f "$CONFDIR/tex32" ] && MOMO_TEX16=0
[ -f "$CONFDIR/no-mipmap" ] && MOMO_MIPMAP=3
[ -f "$CONFDIR/mipmap-on" ] && MOMO_MIPMAP=0
[ -f "$CONFDIR/nohighp" ] && MOMO_NOHIGHP=1
[ -f "$CONFDIR/highp" ] && MOMO_NOHIGHP=0
[ -f "$CONFDIR/gl-batch" ] && MOMO_BATCH=1
[ -f "$CONFDIR/no-batch" ] && MOMO_BATCH=0
# Crusty/SDL: sin vsync del presentador por defecto en perf (el log
# v2.2 mostraba SDL_RENDER_VSYNC=1; doble espera con el juego puede
# cuantizar a 15/20/30 fps). conf/crusty-vsync lo reactiva.
MOMO_CRUSTY_VSYNC=1
[ "$MOMO_PERF" = "1" ] && MOMO_CRUSTY_VSYNC=0
[ -f "$CONFDIR/crusty-vsync" ] && MOMO_CRUSTY_VSYNC=1
MOMO_CRUSTY_GLES=32
[ -f "$CONFDIR/crusty-gles2" ] && MOMO_CRUSTY_GLES=20
MOMO_LIBGL_FPS=0
[ -f "$CONFDIR/profile" ] && MOMO_LIBGL_FPS=1
echo "Weston/crusty: render=${MOMO_RENDER_W}x${MOMO_RENDER_H} panel=${DISPLAY_WIDTH}x${DISPLAY_HEIGHT} FPS=$MOMO_CRUSTY_FPS crusty_vsync=$MOMO_CRUSTY_VSYNC gles=$MOMO_CRUSTY_GLES box86_log=$MOMO_BOX86_LOG callret=$MOMO_CALLRET safeflags=$MOMO_SAFEFLAGS forward=$MOMO_FORWARD tex16=$MOMO_TEX16 mipmap=$MOMO_MIPMAP nohighp=$MOMO_NOHIGHP recyclefbo=$MOMO_RECYCLEFBO batch=$MOMO_BATCH profile=$MOMO_LIBGL_FPS"
# Perfil exhaustivo opt-in (conf/profile): cada 5 s CPU por proceso,
# frecuencias, temperatura y memoria al log. Sirve para distinguir
# CPU saturada (box86 ~100% de un nucleo) de espera por vsync/sleep
# GMS (fps clavados en 15/20/30 con CPU baja). Cuesta algo: solo
# para diagnosticar una sesion, borrar el archivo despues.
MOMO_PROFILE_PID=""
if [ -f "$CONFDIR/profile" ]; then
  (
    while true; do
      echo "[profile] $(date +%H:%M:%S) freq=$(cat /sys/devices/system/cpu/cpufreq/policy0/scaling_cur_freq 2>/dev/null) gov=$(cat /sys/devices/system/cpu/cpufreq/policy0/scaling_governor 2>/dev/null) temp=$(cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null)"
      grep -E 'MemAvailable|SwapFree' /proc/meminfo 2>/dev/null
      top -b -n 1 2>/dev/null | head -18
      sleep 5
    done
  ) &
  MOMO_PROFILE_PID=$!
fi
$ESUDO env WRAPPED_LIBRARY_PATH="$GAMEDIR/libs.armhf:/usr/lib:/usr/lib32" \
  CRUSTY_RESOLUTION="${MOMO_RENDER_W}x${MOMO_RENDER_H}" CRUSTY_GLES="$MOMO_CRUSTY_GLES" SDL_RENDER_VSYNC="$MOMO_CRUSTY_VSYNC" SDL_HINT_RENDER_SCALE_QUALITY=0 \
  CRUSTY_FPS="$MOMO_CRUSTY_FPS" CRUSTY_SHOW_CURSOR=0 \
  WESTON_HEADLESS_WIDTH="${MOMO_RENDER_W}" WESTON_HEADLESS_HEIGHT="${MOMO_RENDER_H}" \
  $weston_dir/westonwrap32.sh headless noop kiosk crusty_glx_gl4es \
  BOX86_LD_LIBRARY_PATH="$GAMEDIR/libs.x86:$GAMEDIR/box86/lib:$GAMEDIR/gamedata:/usr/lib32:./:lib/:lib32/:x86/" \
  BOX86_LOG="$MOMO_BOX86_LOG" BOX86_DYNAREC=1 BOX86_DLSYM_ERROR=0 \
  BOX86_DYNAREC_BIGBLOCK=2 BOX86_DYNAREC_FORWARD="$MOMO_FORWARD" BOX86_DYNAREC_X87DOUBLE=0 \
  BOX86_DYNAREC_STRONGMEM=0 BOX86_DYNAREC_SAFEFLAGS="$MOMO_SAFEFLAGS" \
  BOX86_DYNAREC_FASTNAN=1 BOX86_DYNAREC_FASTROUND=1 \
  BOX86_DYNAREC_CALLRET="$MOMO_CALLRET" \
  BOX86_SHOWSEGV=1 BOX86_SHOWBT=1 \
  BOX86_ALLOWMISSINGLIBS=1 BOX86_SDL2_JGUID=1 \
  LIBGL_NOBANNER=1 LIBGL_NOERROR=1 LIBGL_FORCE16BITS="$MOMO_TEX16" LIBGL_MIPMAP="$MOMO_MIPMAP" LIBGL_NOHIGHP="$MOMO_NOHIGHP" LIBGL_RECYCLEFBO="$MOMO_RECYCLEFBO" LIBGL_BATCH="$MOMO_BATCH" LIBGL_VSYNC=0 LIBGL_FPS="$MOMO_LIBGL_FPS" \
  ALSOFT_DRIVERS=alsa ALSOFT_CONF="$CONFDIR/alsoft.conf" \
  ALSOFT_LOGLEVEL="$MOMO_ALSOFT_LOG" \
  HOME="$HOME" XDG_CONFIG_HOME="$HOME/.config" \
  "$GAMEDIR/box86/box86" "$GAMEDIR/gamedata/MomodoraRUtM" -game game.unx
MOMO_EXIT=$?
[ -n "$MOMO_PROFILE_PID" ] && kill "$MOMO_PROFILE_PID" 2>/dev/null
echo "Momodora exit code: $MOMO_EXIT"

$ESUDO $weston_dir/westonwrap32.sh cleanup
if [[ "$PM_CAN_MOUNT" != "N" ]]; then
  $ESUDO umount "${weston_dir}" 2>/dev/null
fi
pm_finish
