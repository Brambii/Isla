class_name Curves
extends RefCounted
## Curvas evaluadas a mano (Unidad 2). Sin usar Curve3D ni Path3D de Godot.


## Bézier cúbica: B(t) = (1-t)^3 P0 + 3(1-t)^2 t P1 + 3(1-t) t^2 P2 + t^3 P3
static func bezier(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, t: float) -> Vector3:
	var u := 1.0 - t
	return u * u * u * p0 + 3.0 * u * u * t * p1 + 3.0 * u * t * t * p2 + t * t * t * p3


## B-spline cúbica uniforme CERRADA. s va de 0 a n (n = número de puntos de control);
## cada tramo usa 4 puntos de control consecutivos y la curva no pasa por ellos (los "jala").
static func bspline_closed(pts: Array[Vector3], s: float) -> Vector3:
	var n := pts.size()
	var fl := floorf(s)
	var t := s - fl
	var i := int(fl) % n
	var p0 := pts[i]
	var p1 := pts[(i + 1) % n]
	var p2 := pts[(i + 2) % n]
	var p3 := pts[(i + 3) % n]
	var t2 := t * t
	var t3 := t2 * t
	var b0 := pow(1.0 - t, 3.0) / 6.0
	var b1 := (3.0 * t3 - 6.0 * t2 + 4.0) / 6.0
	var b2 := (-3.0 * t3 + 3.0 * t2 + 3.0 * t + 1.0) / 6.0
	var b3 := t3 / 6.0
	return b0 * p0 + b1 * p1 + b2 * p2 + b3 * p3
