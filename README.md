# 🌙 Momodora: Reverie Under the Moonlight para PortMaster

![Portada de Momodora: Reverie Under the Moonlight](screenshots/cover.png)

Metroidvania de Bombservice (2016): Kaho, sacerdotisa de Lun, cruza una tierra maldita a golpe de hoja de arce y arco en busca de una audiencia con la Reina. Pixel art precioso, jefes duros pero justos, mapa que se abre poco a poco y una banda sonora que se te queda dentro. Port no oficial **v2.8 BYOF** para consolas con PortMaster (Knulli / ROCKNIX): **el zip no trae el juego**, necesitas tu copia de Steam.

## 🖼️ Capturas en partida

|  |  |  |
| :---: | :---: | :---: |
| <a href="screenshots/screenshot-1.png"><img src="screenshots/screenshot-1.png" width="260" alt="Kaho ante la catedral bajo la luna roja"></a><br>La catedral | <a href="screenshots/screenshot-2.png"><img src="screenshots/screenshot-2.png" width="260" alt="Kaho junto a la campana del bosque"></a><br>La campana | <a href="screenshots/screenshot-3.png"><img src="screenshots/screenshot-3.png" width="260" alt="Exploración en el bosque azul"></a><br>El bosque |

Capturas del juego vía la comunidad de Steam; la portada de arriba es el artwork oficial.

## ✨ Qué trae

- 🇪🇸 **Español del propio juego** (elegirlo en las opciones)
- ✅ **BYOF:** aporta tu copia de Steam (app 428550, depot **Linux** 428552); sin datos del juego en el zip ni en este repo
- ✅ Confirmado en **RG40XX H/Knulli**: con **calidad gráfica baja** y zoom entero según panel (640×480 → x2) funciona muy bien y la música va perfecta
- ⚠️ En calidad media/alta no va bien en esta gama (probado): la v2.8 deja **baja por defecto**
- 🔧 Técnica: el juego es YYC (código compilado, sin bytecode), así que se ejecuta el runner Linux i386 original de tu copia con **box86 + WestonPack32**

## 📥 Instalación

1. Descarga `momodora-v2.8.zip` de la [release v2.8](https://github.com/Smok8/momodora-portmaster/releases/tag/v2.8) y cópialo a `ports/autoinstall` de la SD (Knulli: `/userdata/roms/ports/autoinstall`; ROCKNIX: `/roms/ports/autoinstall`). Abre PortMaster y se instala solo.
2. En Steam (Win+R → `steam://open/console`): `download_depot 428550 428552` — es el depot **Linux**, el de Windows no sirve aquí.
3. Copia **todo** su contenido en `ports/momodora/gamedata/`, conservando la carpeta `assets/` dentro: debe quedar `gamedata/MomodoraRUtM`, `gamedata/libsteam_api.so` y `gamedata/assets/game.unx`.
4. Primer arranque lento: PortMaster descarga el runtime WestonPack si hay red. Dale un minuto y a jugar.

¿Ya tienes la v2.7? Hay parche v2.7→v2.8 descomprimido encima de `ports/` (nunca en autoinstall); tus `gamedata/` y guardados quedan intactos. Reinstalar el completo encima también conserva `gamedata/` y `conf/`.

🛒 Steam: https://store.steampowered.com/app/428550/

## 🎮 Controles

Rótulos físicos Nintendo, como los pinta el propio juego:

- **Cruceta / stick izquierdo:** moverse
- **A:** salto / confirmar · **B:** esquivar / cancelar
- **X:** ataque · **Y:** objeto
- **LB:** cambiar objeto · **RB:** ataque a distancia · **R2:** también esquiva
- **L2 / R3 (mantener):** mapa · **Start:** menú/pausa · **Select + Start:** salir

Si remapeaste teclas dentro del juego, vuelve a los valores por defecto o ajusta `momodora.gptk`.

## 📚 Cómo se ha hecho

- [COMO-SE-HIZO.md](COMO-SE-HIZO.md) — historia completa v1→v2.8: por qué GMLoaderNext era imposible (YYC), box86 + WestonPack32, rendimiento y fallos por versión
- [BUILD.md](BUILD.md) — cómo se monta el paquete y hashes
- [ESTADO.md](ESTADO.md) — estado, hashes y qué queda sin probar
- [README-port.md](README-port.md) — readme del paquete: ajustes en `conf/`, interruptores de rendimiento y diagnóstico
- [EVALUACION-ANDROID.md](EVALUACION-ANDROID.md) — por qué no hay APK propio y la vía Winlator/GameHub
- `package/` — lanzador, `momodora.gptk`, metadatos y licencias, sin binarios ni datos del juego

## ⚠️ Limitaciones honestas

- **Calidad baja obligatoria** en esta gama; media/alta quedan solo como interruptores de prueba en `conf/`.
- El último remapeo de botones faciales de la v2.8 sigue el esquema que pinta el propio juego; su confirmación en hardware queda pendiente de anotar.
- ROCKNIX sin confirmar en hardware. Primer arranque lento (box86 + Weston).
- Android: sin APK propio; la vía práctica es Winlator/GameHub con tu copia Windows, sin probar aún.
- Si algo falla, pasa consola, firmware y el `log.txt` de `ports/momodora/`.

## 📄 Licencia

Momodora: Reverie Under the Moonlight es un juego comercial de **Bombservice**: este repo y el zip son solo lanzador y documentación, sin datos del juego. box86 y OpenAL van con sus licencias en `package/momodora/licences/`.

📣 Canal del taller: https://t.me/smok008/425
