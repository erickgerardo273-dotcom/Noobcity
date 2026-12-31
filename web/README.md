# NoobCity Web

Prototipo jugable en navegador con Three.js. Incluye ciudad procedural, NPC Noob, controles táctiles/teclado, cámara de seguimiento, interacción para entrar/salir del Corvette y botón de acción.

## Modelos requeridos
Coloca los archivos originales en `web/assets/3d/` con estos nombres exactos:
- `corvette_stingray.glb`
- `roblox-noob.glb`
- `ak-47.glb`

Si faltan, el prototipo usa un bloque provisional para el jugador y el auto. Para ejecutar con modelos, sirve la carpeta `web/` por HTTP (por ejemplo `python -m http.server 8000` desde esa carpeta). Three.js se obtiene de jsDelivr, por lo que requiere internet.

## Port a Android
Esta carpeta es el prototipo web, no un APK. El port nativo se mantiene en la raíz del repo mediante Godot y GitHub Actions. Los GLB deben importarse en Godot y referenciarse desde la escena/scripts antes de que el APK use los modelos reales.