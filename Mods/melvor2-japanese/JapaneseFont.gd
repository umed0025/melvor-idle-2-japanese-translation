extends Node

# The game's fonts fall back to Noto Sans SC for Japanese text, which draws Chinese glyph shapes.
const Compatibility := preload("PatchCompatibility.gd")
const GAME_FONTS := "res://Assets/Fonts"
const CHINESE_FONTS := "/Fallback/SC/"
const REGULAR := "NotoSansJP-Regular.otf"
const BOLD := "NotoSansJP-Bold.otf"
const RENDERING_PROPERTIES: Array[StringName] = [
    &"antialiasing", &"generate_mipmaps", &"hinting", &"subpixel_positioning", &"force_autohinter",
    &"multichannel_signed_distance_field", &"msdf_pixel_range", &"msdf_size",
]

var game_directory := OS.get_executable_path().get_base_dir()
var _original_fallbacks: Dictionary[Font, Array] = {}
var _japanese_fonts: Dictionary[Font, FontFile] = {}
var _applied := false


func _ready() -> void:
    if Compatibility.supports_build(game_directory):
        _find_fonts(GAME_FONTS)
        _update_fonts()


func _notification(what: int) -> void:
    if what == NOTIFICATION_TRANSLATION_CHANGED:
        _update_fonts()


func _exit_tree() -> void:
    _set_fonts(false)


func _find_fonts(directory: String) -> void:
    for entry in ResourceLoader.list_directory(directory):
        var path := directory.path_join(entry)
        if entry.ends_with("/"):
            _find_fonts(path.trim_suffix("/"))
        elif entry.get_extension() in ["ttf", "otf", "tres"]:
            var font := load(path) as Font
            if font != null and font.fallbacks.any(_is_chinese):
                _original_fallbacks[font] = font.fallbacks


func _is_chinese(font: Font) -> bool:
    return font != null and font.resource_path.contains(CHINESE_FONTS)


func _update_fonts() -> void:
    _set_fonts(TranslationServer.get_locale().get_slice("_", 0) == "ja")


func _set_fonts(japanese: bool) -> void:
    # A translation notification can arrive before _ready finds the fonts.
    if _original_fallbacks.is_empty() or japanese == _applied:
        return
    _applied = japanese
    for font in _original_fallbacks:
        var fallbacks: Array[Font] = []
        fallbacks.assign(_original_fallbacks[font])
        if japanese:
            var index := fallbacks.find_custom(_is_chinese)
            var japanese_font := _japanese_font(fallbacks[index])
            if japanese_font == null:
                continue
            fallbacks.insert(index, japanese_font)
        font.fallbacks = fallbacks


# Only two weights are packaged: Medium uses Regular, and Black uses Bold.
func _japanese_font(chinese: Font) -> FontFile:
    if not _japanese_fonts.has(chinese):
        var weight := chinese.resource_path.get_file().get_basename().get_slice("_", 1)
        var file := BOLD if weight in ["Bold", "Black"] else REGULAR
        var font := FontFile.new()
        if font.load_dynamic_font((get_script() as Script).resource_path.get_base_dir().path_join(file)) != OK:
            push_warning("Melvor Japanese font could not be loaded: " + file)
            font = null
        elif chinese is FontFile:
            for property in RENDERING_PROPERTIES:
                font.set(property, chinese.get(property))
        _japanese_fonts[chinese] = font
    return _japanese_fonts[chinese]
