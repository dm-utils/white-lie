class_name ArtBackdrop
extends Control
## World decor around the play field (kit design 16.2, family B): foam marks on open sea, lighthouse and boat on sea
## tiles the sim treats as walls. Sits above the island shader and below the board; never takes input.

const SEA := 0
const FOAM_EVERY := 7 # one foam mark per n sea tiles, picked by a fixed hash
# deco: texture name -> foot point in tiles (centre bottom of the texture)
const DECO := {"deco_lighthouse": [Vector2(1.0, 14.6)], "deco_boat": [Vector2(23.8, 3.6), Vector2(13.6, 3.5)]}

var tile_px := 80.0
var _w := 0
var _h := 0
var _tiles: Array = []


func setup(width: int, height: int, tiles: Array, px_per_tile: float) -> ArtBackdrop:
	_w = width
	_h = height
	_tiles = tiles
	tile_px = px_per_tile
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	position = Vector2.ZERO
	size = Vector2(width, height) * px_per_tile
	resized.connect(queue_redraw)
	return self


## Foam marks: sea tiles whose hash hits, so the pattern is fixed per map (pure, tested).
static func foam_tiles(width: int, height: int, tiles: Array) -> Array:
	var out := []
	for y in height:
		for x in width:
			if int(tiles[y * width + x]) == SEA and (x * 7 + y * 13) % FOAM_EVERY == 0:
				out.append(Vector2i(x, y))
	return out


func _draw() -> void:
	var foam := Art.color("foam")
	foam.a = 0.7
	for t in foam_tiles(_w, _h, _tiles):
		var c := (Vector2(t) + Vector2(0.5, 0.55)) * tile_px
		var a := c + Vector2(-0.2, 0) * tile_px
		var b := c + Vector2(0.2, 0) * tile_px
		draw_polyline(PackedVector2Array([a, a.lerp(b, 0.5) + Vector2(0, -0.12 * tile_px), b]), foam, 4.0, true)
	for name in DECO:
		var tex := Art.tex(name)
		if tex == null:
			continue
		# svg/scale 3 imports: draw at the file's base size
		var base := tex.get_size() / 3.0
		for at in DECO[name]:
			var foot: Vector2 = at * tile_px
			draw_texture_rect(tex, Rect2(foot - Vector2(base.x / 2.0, base.y), base), false)
