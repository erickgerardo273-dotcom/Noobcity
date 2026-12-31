# NoobCity — versión HTML

## Ejecutar

1. Descarga o clona este repositorio.
2. Abre una terminal en la carpeta del proyecto.
3. Ejecuta `python -m http.server 8000`.
4. Abre `http://localhost:8000` en tu navegador.

También puedes publicar el repositorio con GitHub Pages: en **Settings → Pages**, selecciona la rama `main` y la carpeta `/ (root)`. Después abre la URL de Pages.

## Controles

- PC: `WASD` o flechas para moverte.
- Móvil: joystick táctil de la esquina inferior izquierda.
- **Entrar coche**: alterna entre caminar y conducir.
- **Reaparecer**: vuelve al punto inicial.
- **Acción** o barra espaciadora: alterna el estado de acción.
- **Cámara**: cambia el ángulo de seguimiento.

## Estado y límites

Esta es la primera versión jugable en navegador. La ciudad, el personaje y el coche usan geometría provisional generada en el propio HTML. Los modelos GLB del paquete descargable no están incluidos todavía como archivos binarios en este repositorio, así que no se cargan desde GitHub por ahora. El juego carga Three.js desde jsDelivr y necesita conexión a internet.

El APK queda fuera de esta fase; primero se valida y mejora la versión HTML.
