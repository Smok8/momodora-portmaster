# Momodora Android BYOF — evaluación honesta

Fecha: 20-12-2026. Petición de Smok: APK donde cada cual suba sus
datos en .zip y lo instale, como Frogatto/Witch Blast Android pero
BYOF.

## Por qué no es como Frogatto/Witch

Frogatto y Witch Blast tienen código fuente: se compilan nativos
arm64 y el APK es el juego. Momodora no: es YYC cerrado. En
PortMaster lo resolvimos ejecutando el runner Linux i386 original
con box86 dentro de Weston, porque Knulli es Linux glibc con
entorno de escritorio disponible vía WestonPack.

Android no da nada de eso gratis:

- **box86 necesita host ARM de 32 bits** (armhf) y librerías nativas
  glibc (libc, OpenGL, OpenAL…) que envuelve. Android es bionic,
  no glibc, y las consolas son arm64 (Retroid Pocket 5 Snapdragon,
  Ayaneo Pocket Air Mini Helio). box64 no sirve para un binario
  i386 sin capa Wine de por medio.
- **El runner es X11/GLX puro.** Android no tiene X11: haría falta
  embeber un servidor X (tipo XSDL/Termux-X11) y puentear su salida
  a una Surface, con entrada táctil/mando traducida a eventos X.
- **Gráficos:** GLX/OpenGL de escritorio sobre Mali/Adreno exige
  Mesa (VirGL, Zink+Turnip en Snapdragon; en Mali de la Ayaneo,
  VirGL por software, lento).
- **Audio:** OpenAL→ALSA no existe en Android; puente a PulseAudio
  emulado o AAudio.
- **Entorno:** todo eso vive en un rootfs glibc armhf dentro de
  proot, con sus librerías, permisos y SELinux peleando.

Eso, junto, es exactamente lo que es **Winlator**: un proyecto de
años que empaqueta Wine + Box86/Box64 + rootfs Ubuntu + PRoot +
servidor X + Mesa. Construir un APK propio equivalente no es un
v0.1 de una tarde ni de una semana; es replicar Winlator para un
solo juego. Un APK con selector de zip (SAF) y extracción es la
parte fácil (una tarde, patrón Frogatto), pero sin el runtime
debajo no jugaría a nada: entregarlo sería humo.

## La vía práctica hoy: BYOF con Winlator/GameHub

El zip de datos que pide Smok ya encaja en herramientas
existentes, con la copia **Windows** (depot 428551, exe YYC):

1. Bajar el depot Windows en Steam
   (`download_depot 428550 428551`) y comprimir su contenido en
   `momodora.zip`, o copiar la carpeta tal cual al Android.
2. **GameHub** (Play Store, de GameSir): entrar con Steam y
   descargar el juego directamente, o importar la carpeta. Es lo
   más fácil; ojo, código cerrado y con polémicas de telemetría
   reportadas por la comunidad.
3. **Winlator** (APK desde su GitHub, código abierto): crear
   contenedor, copiar el juego a la carpeta compartida y lanzar el
   exe. En la Retroid (Snapdragon/Adreno) Turnip+Zink debería ir
   sobrado para un 2D 320×240; en la Ayaneo (Mali) toca VirGL y es
   experimento dudoso.
4. Controles: mando físico mapeado como XInput; táctiles de
   Winlator/GameHub como respaldo. Calidad gráfica baja también
   aquí por prudencia, zoom x2/x3 según pantalla.

Sin probar en las consolas de Smok: queda como guía, no como
resultado. Si lo prueba en la Retroid, el dato vale oro.

## Si aun así se quiere APK propio: plan por fases

1. **Spike runtime (la fase dura):** proot + rootfs Debian armhf
   mínimo + box86 compilado para ese rootfs + Xvfb/XSDL embebido +
   gl4es/Mesa VirGL + puente de audio. Criterio de éxito: el runner
   arranca y se ve el menú en la Retroid. Semanas, sin garantía.
2. **BYOF zip:** selector SAF, validación (exe/assets o
   MomodoraRUtM+assets/game.unx), extracción con progreso,
   guardados persistentes. Fácil, patrón Frogatto/Witch.
3. **Entrada:** mando físico→teclado X (mismo mapa que PortMaster
   v2.8), táctiles que se ocultan con mando.
4. **Empaquetado:** APK firmado, post NO PUBLICAR hasta prueba en
   Retroid y Ayaneo.

Recomendación: probar primero Winlator/GameHub en la
Retroid (cero construcción, respuesta en una tarde). Si funciona,
Momodora Android ya existe para quien tenga su copia; el APK propio
solo compensaría como proyecto largo de aprendizaje.
