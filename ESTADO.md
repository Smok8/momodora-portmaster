# ESTADO — Momodora PortMaster v2.8

- **Confirmado en RG40XX H/Knulli** (2026-12-20): calidad gráfica **baja** por defecto + zoom
  entero según panel (640×480 → x2) funciona muy bien, música perfecta. En calidad media no va
  bien: tiene que ser en baja, y así queda por defecto en la v2.8.
- Menú con Start (Shift), mapa manteniendo L2/R3.
- Último cambio en la misma v2.8: controles faciales corregidos según la pantalla de tipo de
  control del propio juego (A salto, B esquivar, X ataque, Y objeto, LB cambiar, RB distancia).
  Ese mapeo concreto queda **pendiente de confirmación en hardware** anotada.
- Publicado en el canal: https://t.me/smok008/425
- ROCKNIX sin confirmar. Android sin APK propio (ver EVALUACION-ANDROID.md); vía Winlator/GameHub sin probar.

## Hashes

- Completo `momodora-v2.8.zip` SHA-256: `1d1e180748d52731d9e7abc537fc67dbd7eac16036fee0b58bca9df22f83e87b`
- Parche v2.7→v2.8 SHA-256: `ebb92d45a20cb1ce044dafe64a3912c65a84e71919ae28b39e33197b6eff6dcd`

## Qué no va en el repo

Datos del juego (BYOF, copyright Bombservice), binarios box86/libs armhf ni zips jugables:
el zip va como asset de la release. En el repo: documentación, lanzador, `.gptk`, metadatos,
portada/captura y licencias de box86/OpenAL.
