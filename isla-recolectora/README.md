# Isla Recolectora (Godot 4.3, GL Compatibility)

Juego 3D de recolección: junta las 12 monedas antes de que se acabe el tiempo (90 s) y esquiva los 3 obstáculos (3 vidas).

Controles: WASD o flechas = mover · ESPACIO = saltar · SHIFT = correr · R = reiniciar.

## Cómo abrirlo y exportarlo a web
1. Abre Godot 4.3 o más nuevo → Importar → selecciona `project.godot`.
2. Proyecto → Exportar → preset **Web** (ya viene en `export_presets.cfg`). Si pide plantillas: Editor → Administrar plantillas de exportación → Descargar.
3. Exportar proyecto → `build/index.html`.
4. Para probarlo en el navegador necesitas un servidor local (no abre con doble clic): `python3 -m http.server -d build 8000` y entra a http://localhost:8000
5. Para entregarlo, sube la carpeta `build/` a itch.io (zip, "play in browser") o a GitHub Pages.

## Mapa de archivos (para la defensa)
| Archivo | Qué hace | Unidad / rol |
|---|---|---|
| `terrain.gd` | Terreno con `ArrayMesh` hecho a mano: vértices, normales por diferencias finitas, colores, UV, índices; textura generada | U3, Mundo |
| `fractal.gd` | Árboles con regla recursiva (2 ramas hijas, ×0.72 de largo, ×0.7 de grosor) dibujados con MultiMesh | U2/U3, Mundo |
| `water.gdshader` | Shader: olas con `sin`/`cos` y `TIME`, luz en bandas con N·L | U4, Mundo |
| `main.gd` | Sol (luz direccional con sombras), ambiente, colocación de objetos, colisiones y estados | U4/U5, Mundo/Juego |
| `player.gd` | Movimiento normalizado, salto con gravedad, cámara suavizada con dt, animación por cuadros clave | U3/U5, Personaje |
| `curves.gd` | Bézier cúbica y B-spline cúbica uniforme cerrada, evaluadas a mano | U2, Juego |
| `obstacle.gd` | Obstáculos que recorren esas curvas | U2, Juego |
| `hud.gd` | HUD 2D con polígono, líneas, círculos y texto; color en HSV; matriz `Transform2D` | U1, Juego |

## Respuestas rápidas para explicar
- **Normalizado:** en diagonal el vector (1,1) mide 1.41; `normalized()` lo deja en 1 y no corre más rápido.
- **Salto sin depender de FPS:** `vel_y += GRAVITY*dt; y += vel_y*dt`.
- **Cámara con dt:** `t = 1 - e^(-k*dt)` y `lerp(pos, objetivo, t)`; el suavizado se ve igual a 30 o 144 FPS.
- **Normal del terreno:** `n = (h(x-e)-h(x+e), 2e, h(z-e)-h(z+e))` normalizada.
- **Bézier cúbica:** `(1-t)³P0 + 3(1-t)²t P1 + 3(1-t)t² P2 + t³P3`; pasa por P0 y P3, y P1/P2 solo la "jalan".
- **B-spline:** no pasa por los puntos de control; cada tramo mezcla 4 puntos con pesos que suman 1; aquí es cerrada.
- **Fractal:** con `max_depth = n` hay `2^(n+1) − 1` ramas por árbol (n=5 → 63).
- **Color del tiempo:** HSV, el matiz H va de 0.33 (verde) a 0 (rojo).

## Hechizo Mutador: dónde cambiar cada cosa
- Luz principal (color/dirección): `main.gd`, `_make_environment()` → `sun.light_color`, `sun.rotation_degrees`.
- Shader de 2 a 4 bandas: `water.gdshader`, `uniform int bands` (o en el material).
- Un nivel más de fractal: `main.gd`, `fractal.max_depth = 5` → 6.
- Velocidad de cámara: `player.gd`, `CAM_SMOOTH`.
- Salto más corto sin tocar gravedad: `player.gd`, `JUMP_SPEED`.
- Caminar → correr: ya cambia la velocidad de la animación con `_anim.speed_scale`; para otra animación, agrega "run" en `_build_animation()`.
- Bézier ↔ B-spline: `main.gd`, `_make_obstacles()` → `kind` y `points` (Bézier usa 4 puntos, B-spline 4 o más).
- HUD a otra esquina: `hud.gd`, `hud_matrix = Transform2D(0.0, Vector2(x, y))`.

## Nota
Este proyecto no se pudo ejecutar en un motor real al generarlo. Ábrelo en Godot hoy y revisa el panel de salida; si hay un error, pásame el mensaje y lo corrijo.
