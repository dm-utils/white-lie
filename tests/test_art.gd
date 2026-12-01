extends RefCounted
## Art layer checks (kit design 16.9): assets load and stay small, SVGs follow the cleaning rules, Art.init,
## and the hide view builds backdrop and frame behind the play field without changing what others see.

const FORBIDDEN := ["<filter", "filter=", "<use", "href=", "<text", "<style", "class=", "<image"]

const ICON_MARKER := "<!-- foreground -->"

var t # the runner: check(ok, what) and files_under(dir, exts)


func run(runner: Node) -> void:
	t = runner
	test_assets()
	test_svg_rules()
	test_icon()
	test_boot()
	test_init()
	test_foam()
	await test_screen()


func test_assets() -> void:
	var first: Dictionary = Art.THEMES[Art.ids()[0]].colors
	for id in Art.ids():
		Art.set_theme(id)
		var colors: Dictionary = Art.THEMES[id].colors
		t.check(first.keys().all(func(k): return colors.has(k)), "theme %s has every colour key" % id)
		for name in Art.THEMES[id].assets:
			var path := "%s%s/%s.svg" % [Art.DIR, id, name]
			if not ResourceLoader.exists(path):
				path = Art.DIR + "shared/" + name + ".svg"
			var tex: Texture2D = load(path) if ResourceLoader.exists(path) else null
			t.check(tex != null and tex.get_width() > 0 and tex.get_height() > 0, "art asset loads: " + path)
			if tex != null:
				t.check(maxi(tex.get_width(), tex.get_height()) <= 2048, "art asset at most 2048 px: " + path)
			t.check(Art.tex(name) == tex, "Art.tex finds " + name)
			var imp := FileAccess.get_file_as_string(path + ".import")
			t.check(imp.contains("svg/scale=3.0") and imp.contains("mipmaps/generate=true"), "art import 3x with mipmaps: " + path)
	Art.set_theme(Art.ids()[0])


func test_svg_rules() -> void:
	var files: Array = t.files_under(Art.DIR, [".svg"]) + ["res://icon.svg"]
	for path in files:
		var text := FileAccess.get_file_as_string(path)
		var bad: Array = FORBIDDEN.filter(func(f): return text.contains(f))
		t.check(text != "" and bad.is_empty(), "svg clean %s %s" % [path, bad])
	var icon := FileAccess.get_file_as_string("res://icon.svg")
	t.check(icon.contains('viewBox="0 0 128 128"'), "icon viewBox 128")
	t.check(not FileAccess.file_exists(Art.DIR + "seal_barrel/icon_candidate.svg"), "no icon candidate left")


## Icon layers (kit design 16.7): marker once, background layer opaque, foreground layer has transparent pixels.
func test_icon() -> void:
	var svg := FileAccess.get_file_as_string("res://icon.svg")
	t.check(svg.count(ICON_MARKER) == 1, "icon marker occurs exactly once")
	t.check(svg.count("<!--") == 1, "marker is the only comment in the icon")
	for n in [128, 1024]:
		t.check(_min_alpha(_render(svg, n)) >= 1.0, "icon opaque at %d" % n)
	var at := svg.find(ICON_MARKER)
	var defs_end := svg.find("</defs>")
	t.check(at > 0 and defs_end > 0 and defs_end < at, "marker comes after the defs")
	if at < 0 or defs_end < 0:
		return
	var background := svg.substr(0, at) + "</svg>"
	var foreground := svg.substr(0, defs_end + 7) + "\n" + svg.substr(at + ICON_MARKER.length())
	t.check(_min_alpha(_render(background, 128)) >= 1.0, "background layer renders opaque at 128")
	t.check(_min_alpha(_render(foreground, 128)) <= 0.0, "foreground layer has transparent pixels at 128")
	t.check(_opaque_count(_render(foreground, 128)) > 400, "foreground layer draws the motif")


## Boot colour (kit design 16.13): project splash, clear colour and web include all equal the theme's boot.
func test_boot() -> void:
	var boot: Color = Art.THEMES[Art.ids()[0]].colors.boot
	var near := func(c: Color) -> bool:
		return absf(c.r - boot.r) < 1.5 / 255.0 and absf(c.g - boot.g) < 1.5 / 255.0 and absf(c.b - boot.b) < 1.5 / 255.0 and c.a == 1.0
	t.check(near.call(ProjectSettings.get_setting("application/boot_splash/bg_color")), "boot splash colour equals boot")
	t.check(near.call(ProjectSettings.get_setting("rendering/environment/defaults/default_clear_color")), "clear colour equals boot")
	t.check(ProjectSettings.get_setting("application/boot_splash/show_image") == false, "boot splash shows no image")
	var presets := FileAccess.get_file_as_string("res://export_presets.cfg")
	var include := ""
	for line in presets.split("\n"):
		if line.begins_with("html/head_include="):
			include = line
	var re := RegEx.create_from_string("#[0-9A-Fa-f]{6}")
	var found := re.search_all(include)
	t.check(found.size() == 2 and found.all(func(m): return m.get_string().to_upper() == "#" + boot.to_html(false).to_upper()), "web include has exactly two colours, both boot")
	t.check(include.contains("theme-color") and include.contains("body{background:"), "web include sets theme-color and body background")


func _render(svg: String, n: int) -> Image:
	var img := Image.new()
	img.load_svg_from_string(svg, n / 128.0)
	return img


func _min_alpha(img: Image) -> float:
	var low := 1.0
	for y in img.get_height():
		for x in img.get_width():
			low = minf(low, img.get_pixel(x, y).a)
	return low


func _opaque_count(img: Image) -> int:
	var n := 0
	for y in range(0, img.get_height(), 2):
		for x in range(0, img.get_width(), 2):
			if img.get_pixel(x, y).a > 0.5:
				n += 1
	return n


func test_init() -> void:
	Art.init({"shot": "x", "theme": "nope"})
	t.check(Art.still and Art.theme == Art.ids()[0], "shot freezes decor; unknown theme gives the default")
	Art.init({"theme": Art.ids()[-1]})
	t.check(not Art.still and Art.theme == Art.ids()[-1], "theme argument picks the theme")
	t.check(Art.theme_name(Art.ids()[0]) != "", "theme has a name")
	t.check(Art.color("no_such_key") == Color.MAGENTA, "missing colour is magenta")
	Art.init({})


func test_foam() -> void:
	var tiles := [0, 0, 1, 2, 0, 4, 0, 0, 0, 0, 3, 0]
	var foam: Array = ArtBackdrop.foam_tiles(4, 3, tiles)
	t.check(foam.all(func(p): return tiles[p.y * 4 + p.x] == 0), "foam only on open sea")
	t.check(foam == ArtBackdrop.foam_tiles(4, 3, tiles), "foam pattern fixed per map")


func test_screen() -> void:
	var view: Node2D = load("res://view/hide_view.tscn").instantiate()
	t.add_child(view)
	await t.get_tree().process_frame
	var bd: ArtBackdrop = view.backdrop
	t.check(bd != null and bd.get_parent() == view, "hide view has a backdrop")
	if bd != null:
		t.check(bd.get_index() < view.board.get_index() and bd.z_index <= view.board.z_index, "backdrop behind the board")
		t.check(bd.mouse_filter == Control.MOUSE_FILTER_IGNORE, "backdrop takes no input")
	var frame: ArtFrame = null
	for c in view.hud.get_parent().get_children():
		if c is ArtFrame:
			frame = c
	t.check(frame != null and frame.get_index() < view.hud.get_index(), "frame behind the HUD")
	if frame != null:
		t.check(frame.mouse_filter == Control.MOUSE_FILTER_IGNORE, "frame takes no input")
	# others see a disguised hider exactly as the real prop: one texture per kind
	var kinds: Array = HideSim.kind_names()
	for k in kinds.size():
		var sp: Sprite2D = view._prop_sprite(k)
		t.check(sp.texture == view._texture(k) and sp.texture == view._texture(k), "one texture for prop " + str(kinds[k]))
		var foot := sp.offset.y * sp.scale.y
		t.check(is_equal_approx(sp.texture.get_width() * sp.scale.x, view.PROP_PX) and is_equal_approx(foot, -50.0 * view.PROP_PX / 200.0), "prop size unchanged: " + str(kinds[k]))
		sp.free()
	var barrel: int = kinds.find("barrel")
	t.check(barrel >= 0 and view._own_texture(barrel) == Art.tex("piece_seal_barrel"), "own barrel shows the seal")
	t.check(barrel >= 0 and view._texture(barrel) == Art.tex("piece_barrel"), "others see the plain barrel")
	view.queue_free()
	await t.get_tree().process_frame
