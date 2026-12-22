# BUILD — Momodora PortMaster v2.8

No hay compilación del juego: es YYC cerrado. El paquete v2.8 se monta con el lanzador
`package/Momodora.sh`, `package/momodora/momodora.gptk`, metadatos y runtime box86 + libs armhf
(libasound/libopenal/libsndio), que **no** van en este repo (binarios; ver COMO-SE-HIZO.md
para origen y versiones). WestonPack32 lo descarga PortMaster en el primer arranque.

Verificación de v2.8: `unzip -t`, `bash -n`, `port.json` version 4 y `exp:false`, ejecutables en
el zip, cero symlinks, parche simulado sobre v2.7 con `gamedata/` y `conf/` intactos, y cero
datos del juego en el zip (BYOF).

## Hashes

- Completo `momodora-v2.8.zip` SHA-256: `e5b845fcdeac1abbb22fcd17e4bf83fab3d7338dbbadf9c642c680ab4903b9bb`
- Parche v2.7→v2.8 (encima de `ports/`) SHA-256: `ebb92d45a20cb1ce044dafe64a3912c65a84e71919ae28b39e33197b6eff6dcd`
