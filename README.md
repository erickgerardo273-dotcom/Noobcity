# NoobCity

Juego 3D de mundo abierto para Android: ciudad low-poly, ciudadanos Noob, conducción arcade y controles táctiles.

## Compilar APK con GitHub Actions
1. Abre **Actions** en este repositorio.
2. Activa los workflows si GitHub lo solicita.
3. Ejecuta **Build Android APK** con **Run workflow**.
4. Descarga el APK desde **Artifacts** de la ejecución.

## Abrir en Godot
- Godot **4.3.x** (proyecto inicial).
- Abre la carpeta raíz del repositorio.
- La escena principal es `res://main.tscn`.

## Estado
Prototipo inicial: ciudad procedural low-poly, cámara en tercera persona, movimiento a pie y vehículo arcade con controles táctiles. Los modelos GLB subidos por el autor se integrarán en `assets/models/` cuando estén disponibles en el repositorio.

## Controles
- Joystick izquierdo: caminar / conducir.
- Botón **ENTRAR / SALIR**: cambiar entre personaje y Corvette.
- Botón **NOOB**: reaparecer como personaje.
- Botón **ACCIÓN**: acción arcade ficticia (sin contenido realista).


## Prototipo web

Hay una versión jugable de navegador en [`web/index.html`](web/index.html), basada en Three.js. Para ejecutarla con los modelos GLB, coloca los tres modelos en `web/assets/3d/` (ver [`web/README.md`](web/README.md)). También se mantiene el proyecto nativo Godot para el port Android; `scripts/game.gd` ya intenta cargar los GLB desde `assets/3d/` cuando estén presentes y usa figuras provisionales si faltan.

**Importante:** los modelos GLB no están confirmados todavía en el árbol de GitHub. El paquete ZIP adjunto contiene el HTML y los tres modelos completos; hay que copiar `assets/3d/` a la carpeta `web/assets/3d/` y a `assets/3d/` del proyecto Godot antes de compilar el APK.
