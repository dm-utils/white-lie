class_name Art
extends RefCounted
## Art layer (kit design 16.8): theme table, textures, depth helpers. One theme, no setting (family B, 16.5).
## boot = colour before the first frame (design 16.13); the start screen is sky 7FD8F0, not bg_top of the play screen.
## Same names and signatures as the kit games so it can move to the kit later; numbers option unused here.

const DIR := "res://assets/art/"
const THEMES := { # first key is the default
	"seal_barrel": {"name": {"nl": "Zeehond in de ton", "en": "Seal in the barrel"},
		"colors": {"boot": Color("7FD8F0"), "bg_top": Color("4FB8EE"), "bg_bottom": Color("C9F0F7"), "board": Color("F6DFA8"),
			"frame": Color("3FA7D6"), "shadow": Color(0, 0, 0, 0.28), "side": Color("D9924A"),
			"gloss": Color(1, 1, 1, 0.55), "text": Color("2B3A4A"), "dim": Color("5A6878"), "accent": Color("FFC530"),
			"button": Color("FF8A3D"), "button_pressed": Color("D9702A"), "button_text": Color("FFFFFF"),
			"badge": Color("2B3A4A"), "badge_text": Color("FFFFFF"),
			"ink": Color("2B3A4A"), "sea": Color("35B8D8"), "shallow": Color("5FD3C9"), "deep": Color("1F8FB8"),
			"abyss": Color("1B78A8"), "foam": Color("FFFFFF"), "dock": Color("F0B56A"), "dock_side": Color("B5703A"),
			"roof": Color("E8528A"), "roof_side": Color("B83A6A"), "flag_1": Color("FF8A3D"), "flag_2": Color("FFC530"),
			"flag_3": Color("5BD66B"), "flag_4": Color("E8528A")},
		"assets": ["piece_barrel", "piece_crate", "piece_buoy", "piece_seal_barrel", "deco_lighthouse", "deco_boat",
			"frame_starfish", "frame_shell"]},
}

static var theme := ""
static var numbers := false
static var still := false
static var _tex := {}


## --shot freezes ambient motion; --theme picks a theme (unknown id: default). No settings file in White Lie.
static func init(debug: Dictionary) -> void:
	still = debug.has("shot")
	theme = ids()[0]
	set_theme(str(debug.get("theme", "")))
	numbers = debug.has("numbers")


static func ids() -> PackedStringArray:
	return PackedStringArray(THEMES.keys())


static func _active() -> Dictionary:
	return THEMES.get(theme, THEMES[ids()[0]])


static func color(key: String) -> Color:
	var c: Dictionary = _active().colors
	if not c.has(key):
		push_error("Art: no colour " + key)
		return Color.MAGENTA
	return c[key]


static func tex(name: String) -> Texture2D:
	var id := theme if theme != "" else ids()[0]
	var key := id + "/" + name
	if not _tex.has(key):
		var path := DIR + key + ".svg"
		if not ResourceLoader.exists(path):
			path = DIR + "shared/" + name + ".svg"
		_tex[key] = load(path) if ResourceLoader.exists(path) else null
	return _tex[key]


static func theme_name(id: String) -> String:
	var names: Dictionary = THEMES.get(id, THEMES[ids()[0]]).name
	return str(names.get(TranslationServer.get_locale().left(2), names.en))


static func set_theme(id: String) -> void:
	if THEMES.has(id):
		theme = id


static func set_numbers(on: bool) -> void:
	numbers = on


## Shadow and side face under a rounded piece (16.4); returns the top-face rect.
static func draw_depth(ci: CanvasItem, rect: Rect2, radius: float, cell: float, lifted: bool) -> Rect2:
	var lift := 0.04 * cell if lifted else 0.0
	var side := 0.06 * cell
	var off := Vector2(0, 0.05 * cell * (2.0 if lifted else 1.0))
	var sh := color("shadow")
	# soft edge: outline 3 % larger at half alpha, no blur shader
	_round_rect(ci, rect.grow(rect.size.x * 0.015).grow_side(SIDE_BOTTOM, side), radius, Color(sh, sh.a * 0.5), off)
	_round_rect(ci, rect.grow_side(SIDE_BOTTOM, side), radius, sh, off)
	var top := Rect2(rect.position - Vector2(0, side + lift), rect.size)
	_round_rect(ci, Rect2(top.position, rect.size + Vector2(0, side)), radius, color("side"), Vector2.ZERO)
	return top


static func draw_badge(ci: CanvasItem, rect: Rect2, value: int, cell: float) -> void:
	var c := rect.end - Vector2.ONE * 0.18 * cell
	ci.draw_circle(c, 0.18 * cell, color("badge"))
	var font := ThemeDB.fallback_font
	var fs := int(0.26 * cell)
	ci.draw_string(font, c + Vector2(-0.18 * cell, fs * 0.35), str(value), HORIZONTAL_ALIGNMENT_CENTER, 0.36 * cell, fs, color("badge_text"))


static func style_button(b: Button) -> void:
	for state in ["font_color", "font_hover_color", "font_focus_color"]:
		b.add_theme_color_override(state, color("button_text"))
	b.add_theme_color_override("font_pressed_color", color("button_text"))


static func style_label(l: Label, key: String) -> void:
	l.add_theme_color_override("font_color", color(key))


static func _round_rect(ci: CanvasItem, r: Rect2, radius: float, c: Color, off: Vector2) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = c
	sb.set_corner_radius_all(int(radius))
	sb.anti_aliasing = true
	ci.draw_style_box(sb, Rect2(r.position + off, r.size))
