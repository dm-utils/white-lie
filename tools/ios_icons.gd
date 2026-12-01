extends SceneTree
## iOS app icons from icon.svg: godot --headless --path . -s res://tools/ios_icons.gd
## Opaque full squares, no fill colour: icon.svg is opaque itself (App Store rejects alpha); every size rendered from the svg, none scaled down.
## Also the blank launch image: transparent, so the launch screen is the bare background colour.

# 114, 128, 136, 192: options of the 4.7.2 preset that have no exact size otherwise
const SIZES: Array[int] = [1024, 192, 180, 167, 152, 136, 128, 120, 114, 87, 80, 76, 60, 58, 40, 29, 20]
const MARKER := "<!-- foreground -->"
const DIR := "res://export/ios/icons"
const BLANK := "res://export/ios/blank.png"
const BLANK_SIZE := 64


static func render(n: int) -> Image:
	var img := raster(FileAccess.get_file_as_string("res://icon.svg"), n)
	img.convert(Image.FORMAT_RGB8)
	return img


static func raster(svg: String, n: int) -> Image:
	var img := Image.new()
	img.load_svg_from_string(svg, n / 128.0)
	return img


## {"background", "foreground"}; {} unless the marker occurs exactly once (layers as in white-kit design 16.7)
static func layers(svg: String) -> Dictionary:
	if svg.count(MARKER) != 1:
		return {}
	var m := svg.find(MARKER)
	var end := svg.rfind("</svg>")
	var head_end := svg.find(">", svg.find("<svg")) + 1
	if end < m or svg.find("<svg") < 0 or head_end <= 0 or head_end > m:
		return {}
	var defs := svg.find("</defs>")
	var keep := head_end
	if defs >= 0 and defs < m:
		keep = defs + "</defs>".length()
	return {
		"background": svg.substr(0, m) + svg.substr(end),
		"foreground": svg.substr(0, keep) + svg.substr(m + MARKER.length()),
	}


## true when every pixel has alpha 1 at size n
static func opaque(svg: String, n: int) -> bool:
	var img := raster(svg, n)
	if img.is_empty():
		return false
	img.convert(Image.FORMAT_RGBA8)
	var data := img.get_data()
	for i in range(3, data.size(), 4):
		if data[i] != 255:
			return false
	return true


## true when at least one pixel has alpha 0 at size n
static func has_clear(svg: String, n: int) -> bool:
	var img := raster(svg, n)
	if img.is_empty():
		return false
	img.convert(Image.FORMAT_RGBA8)
	var data := img.get_data()
	for i in range(3, data.size(), 4):
		if data[i] == 0:
			return true
	return false


static func blank() -> Image:
	var img := Image.create(BLANK_SIZE, BLANK_SIZE, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	return img


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	for n in SIZES:
		var path := "%s/icon_%d.png" % [DIR, n]
		var err := render(n).save_png(path)
		print("%s %s" % [path, "ok" if err == OK else "error %d" % err])
		if err != OK:
			quit(1)
			return
	var err := blank().save_png(BLANK)
	print("%s %s" % [BLANK, "ok" if err == OK else "error %d" % err])
	quit(0 if err == OK else 1)
