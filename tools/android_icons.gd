extends SceneTree
## Android launcher icons from icon.svg layers (White Kit design 16.3 and 16.7): godot --headless --path . -s res://tools/android_icons.gd
## 192 legacy icon: opaque full square, same render as iOS. Adaptive 108 dp (432 px): background layer plus the
## foreground layer fitted inside the 66 dp safe circle (264 px) so no launcher mask cuts into it

const IosIcons := preload("res://tools/ios_icons.gd")
const DIR := "res://export/android/icons"
const MAIN := "res://export/android/icons/icon_192.png"
const FOREGROUND := "res://export/android/icons/adaptive_foreground_432.png"
const BACKGROUND := "res://export/android/icons/adaptive_background_432.png"
const ADAPTIVE := 432
const SAFE := 264
# px kept free inside the safe circle; alpha that counts as drawn
const MARGIN := 2.0
const VISIBLE := 0.05


static func layers() -> Dictionary:
	return IosIcons.layers(FileAccess.get_file_as_string("res://icon.svg"))


static func main_icon() -> Image:
	return IosIcons.render(192)


static func background() -> Image:
	var l := layers()
	if l.is_empty():
		return Image.new()
	var img := IosIcons.raster(l.background, ADAPTIVE)
	img.convert(Image.FORMAT_RGB8)
	return img


## largest even size that stays MARGIN inside the safe circle, centred
static func foreground() -> Image:
	var l := layers()
	if l.is_empty():
		return Image.new()
	var n := SAFE
	var src := IosIcons.raster(l.foreground, n)
	while n > 2 and reach(src) > SAFE / 2.0 - MARGIN:
		n -= 2
		src = IosIcons.raster(l.foreground, n)
	var img := Image.create(ADAPTIVE, ADAPTIVE, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	src.convert(Image.FORMAT_RGBA8)
	var at := (ADAPTIVE - src.get_width()) >> 1
	img.blit_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(at, at))
	return img


## max distance of a visible pixel from the image centre
static func reach(img: Image) -> float:
	var src := img.duplicate() as Image
	src.convert(Image.FORMAT_RGBA8)
	var w := src.get_width()
	var data := src.get_data()
	var c := Vector2(w, src.get_height()) / 2.0
	var r2 := 0.0
	for i in range(3, data.size(), 4):
		if data[i] > VISIBLE * 255.0:
			var p := (i - 3) / 4
			r2 = maxf(r2, (Vector2(p % w + 0.5, p / w + 0.5) - c).length_squared())
	return sqrt(r2)


static func all() -> Dictionary:
	return {MAIN: main_icon(), FOREGROUND: foreground(), BACKGROUND: background()}


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	var icons := all()
	for path in icons:
		var err: int = icons[path].save_png(path)
		print("%s %s" % [path, "ok" if err == OK else "error %d" % err])
		if err != OK:
			quit(1)
			return
	quit(0)
