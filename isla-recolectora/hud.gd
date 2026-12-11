class_name HUD
extends Control
## HUD dibujado en 2D con primitivas (polígono, línea, círculo, texto) y una
## matriz de transformación 2D para colocarlo. Unidades 1 y 2.

const PLAYING := 0
const WON := 1
const LOST := 2

var score := 0
var total := 12
var time_left := 90.0
var time_total := 90.0
var lives := 3
var state := PLAYING

# Para mover el HUD a otra esquina, cambia el vector de traslación de esta matriz
var hud_matrix := Transform2D(0.0, Vector2(20.0, 20.0))


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var font := ThemeDB.fallback_font
	var vp := get_viewport_rect().size

	# ---- Panel del HUD (todo se dibuja con hud_matrix) ----
	draw_set_transform_matrix(hud_matrix)
	var panel := PackedVector2Array([Vector2(0, 0), Vector2(290, 0), Vector2(320, 30), Vector2(320, 110), Vector2(0, 110)])
	draw_colored_polygon(panel, Color(0, 0, 0, 0.55))
	var border := panel.duplicate()
	border.append(panel[0])
	draw_polyline(border, Color(1, 1, 1, 0.8), 2.0)

	draw_string(font, Vector2(14, 30), "PUNTOS  %d / %d" % [score, total], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color.WHITE)

	# El color del tiempo va de verde (H=0.33) a rojo (H=0) en el modelo HSV
	var ratio := clampf(time_left / time_total, 0.0, 1.0)
	var time_color := Color.from_hsv(ratio * 0.33, 0.85, 1.0)
	var secs := int(ceilf(maxf(time_left, 0.0)))
	draw_string(font, Vector2(14, 60), "TIEMPO  %02d:%02d" % [secs / 60, secs % 60], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, time_color)
	# Barra de tiempo hecha con líneas
	draw_line(Vector2(14, 72), Vector2(306, 72), Color(1, 1, 1, 0.25), 6.0)
	draw_line(Vector2(14, 72), Vector2(14 + 292.0 * ratio, 72), time_color, 6.0)

	# Vidas como círculos
	for i in 3:
		var c := Color(0.9, 0.15, 0.2) if i < lives else Color(0.35, 0.35, 0.35)
		draw_circle(Vector2(26 + i * 28, 94), 9.0, c)

	# ---- Elementos fijos (sin matriz) ----
	draw_set_transform_matrix(Transform2D.IDENTITY)
	draw_string(font, Vector2(0, vp.y - 14), "WASD / flechas: mover   ESPACIO: saltar   SHIFT: correr   R: reiniciar",
		HORIZONTAL_ALIGNMENT_CENTER, vp.x, 16, Color(1, 1, 1, 0.8))

	if state != PLAYING:
		draw_rect(Rect2(Vector2.ZERO, vp), Color(0, 0, 0, 0.6))
		var msg := "¡GANASTE!" if state == WON else "PERDISTE"
		var col := Color.from_hsv(0.33, 0.8, 1.0) if state == WON else Color.from_hsv(0.0, 0.8, 1.0)
		draw_string(font, Vector2(0, vp.y * 0.5), msg, HORIZONTAL_ALIGNMENT_CENTER, vp.x, 72, col)
		draw_string(font, Vector2(0, vp.y * 0.5 + 50), "Puntos: %d / %d   —   Presiona R para jugar de nuevo" % [score, total],
			HORIZONTAL_ALIGNMENT_CENTER, vp.x, 24, Color.WHITE)
