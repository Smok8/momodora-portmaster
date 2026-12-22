# Release v2.8 — Momodora para PortMaster (BYOF)

Texto de la release de GitHub y del post del canal (https://t.me/smok008/425).
Asset `momodora-v2.8.zip` subido a la release (copia saneada con porter Smok); SHA-256
`e5b845fcdeac1abbb22fcd17e4bf83fab3d7338dbbadf9c642c680ab4903b9bb`.
Parche v2.7→v2.8 SHA-256 `ebb92d45a20cb1ce044dafe64a3912c65a84e71919ae28b39e33197b6eff6dcd`.

---

🌙✨ **Momodora: Reverie Under the Moonlight** ✨🌙
*El metroidvania de Kaho, ahora en tu RG* 🍁

Kaho, sacerdotisa de Lun, cruza una tierra maldita a golpe de hoja
de arce y arco en busca de una audiencia con la Reina. Pixel art
precioso, una banda sonora que se te queda dentro, jefes duros pero
justos y un mapa que se abre poco a poco, como debe ser un buen
metroidvania. De Bombservice, con el espíritu de los clásicos y el
corazón de Dark Souls en miniatura.

✅ En **español** del propio juego
✅ **BYOF**: necesitas tu copia de Steam, el zip no trae el juego
✅ Música y controles perfectos en RG40XX H/Knulli
✅ Calidad baja y zoom entero según tu pantalla, por defecto
⚠️ En calidad media/alta no va bien en estas consolas (probado):
   tiene que ser en baja, y así viene ya puesto

🔧 **Técnica del port:** el juego es YYC (código compilado, sin
bytecode), así que se ejecuta el runner Linux i386 original de tu
copia con **box86 + WestonPack32**: box86 traduce x86→ARM en tiempo
real y Weston pone el X11/GLX que Knulli no trae. Nuestro zip solo
trae lanzador y box86; el juego lo pones tú (BYOF).

📦 **Instalación**
1. Zip a `autoinstall/`, abrir PortMaster e instalar.
2. En Steam (Win+R → `steam://open/console`):
   `download_depot 428550 428552` — es el depot **Linux**.
3. Copia todo su contenido en `ports/momodora/gamedata/`,
   conservando la carpeta `assets/` dentro.
4. Primer arranque lento: descarga el runtime WestonPack si hay red.
   Dale un minuto y a jugar.

🎮 **Controles** (como los pinta el propio juego)
Cruceta/stick mover · **A** salto · **B** esquivar · **X** ataque ·
**Y** objeto · **LB** cambiar objeto · **RB** ataque a distancia ·
**Start** menú · **L2/R3** mapa (mantener) · **Select+Start** salir

🛒 Steam: https://store.steampowered.com/app/428550/
Está de oferta a menudo; por lo que cuesta, es un robo a mano armada
al revés. Si te gustan los metroidvania, este se merece un hueco en
la RG. 🌙🍁
