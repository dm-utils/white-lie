class_name ArtFrame
extends Control
## Screen frame (design "Zeehond in de ton"): painted wooden rim, bunting along the top, starfish and shell in the
## lower corners. Drawn behind the HUD labels; never takes input.

const RIM := 26.0
const FLAGS := [0.08, 0.2, 0.8, 0.92] # positions along the bunting line, as in the design
const SAG := 70.0
const FLAG := 40.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(queue_redraw)


## Point on the bunting line at t in 0..1 (quadratic curve between the top corners).
static func bunting(sz: Vector2, t: float) -> Vector2:
	var a := Vector2(RIM, RIM)
	var b := Vector2(sz.x - RIM, RIM)
	var c := Vector2(sz.x / 2.0, RIM + 2.0 * SAG)
	return a.lerp(c, t).lerp(c.lerp(b, t), t)


func _draw() -> void:
	var ink := Art.color("ink")
	var r := Rect2(Vector2.ZERO, size)
	_rim(r.grow(-RIM * 0.5), RIM, ink, 30)
	_rim(r.grow(-RIM * 0.5), RIM * 0.72, Art.color("frame"), 30)
	_rim(r.grow(-2.0), 3.0, Color(1, 1, 1, 0.5), 34)
	# painted highlights on the wood
	var hl := Color(1, 1, 1, 0.35)
	for seg in [[0.05, 0.15, 0.0], [0.24, 0.31, 0.0], [0.71, 0.83, 1.0], [0.11, 0.18, 1.0]]:
		var y: float = RIM * 0.5 + seg[2] * (size.y - RIM)
		draw_line(Vector2(size.x * seg[0], y), Vector2(size.x * seg[1], y), hl, 5.0, true)
	var line := PackedVector2Array()
	for i in 33:
		line.append(bunting(size, i / 32.0))
	draw_polyline(line, ink, 3.0, true)
	for i in FLAGS.size():
		var p := bunting(size, FLAGS[i])
		var tri := PackedVector2Array([p + Vector2(-FLAG * 0.5, -2), p + Vector2(FLAG * 0.5, 2), p + Vector2(0, FLAG * 0.85)])
		draw_colored_polygon(tri, Art.color("flag_%d" % (i + 1)))
		tri.append(tri[0])
		draw_polyline(tri, ink, 2.5, true)
	_corner("frame_starfish", Vector2(RIM + 12, size.y - RIM - 12), 72.0)
	_corner("frame_shell", Vector2(size.x - RIM - 12, size.y - RIM - 12), 68.0)


func _rim(r: Rect2, width: float, c: Color, radius: int) -> void:
	var sb := StyleBoxFlat.new()
	sb.draw_center = false
	sb.border_color = c
	sb.set_border_width_all(int(width))
	sb.set_corner_radius_all(radius)
	sb.anti_aliasing = true
	draw_style_box(sb, r.grow(width * 0.5))


func _corner(name: String, centre: Vector2, w: float) -> void:
	var tex := Art.tex(name)
	if tex == null:
		return
	var h := w * tex.get_height() / tex.get_width()
	draw_texture_rect(tex, Rect2(centre - Vector2(w, h) * 0.5, Vector2(w, h)), false)
