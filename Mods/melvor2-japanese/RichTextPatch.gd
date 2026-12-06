extends RefCounted

var _original := ""
var _written := ""
var _original_wrap: TextServer.AutowrapMode
var _changed_wrap := false
var _color: Color


func _init(label: RichTextLabel, color := Color.TRANSPARENT) -> void:
    _original_wrap = label.autowrap_mode
    _color = color


func candidate(label: RichTextLabel, japanese: bool) -> Variant:
    var displayed := label.get_parsed_text()
    if not _written.is_empty() and displayed == _written:
        if not japanese:
            _restore_wrap(label)
            write(label, _original, _color)
            _written = ""
        return null
    _restore_wrap(label)
    _written = ""
    return displayed if japanese and label.is_visible_in_tree() else null


func refresh(label: RichTextLabel, japanese: bool, sources: Dictionary[String, String]) -> void:
    var displayed: Variant = candidate(label, japanese)
    if displayed != null:
        apply(label, sources.get(displayed, ""))


func apply(label: RichTextLabel, source: String, wrap := -1) -> void:
    if source.is_empty():
        return
    var translated := str(TranslationServer.translate(source))
    if translated == source:
        return
    if wrap >= 0:
        label.autowrap_mode = wrap as TextServer.AutowrapMode
    write(label, translated, _color)
    _original = source
    _written = label.get_parsed_text()
    _changed_wrap = wrap >= 0 and not _written.is_empty()


func _restore_wrap(label: RichTextLabel) -> void:
    if _changed_wrap:
        label.autowrap_mode = _original_wrap
        _changed_wrap = false


static func write(label: RichTextLabel, value: String, color := Color.TRANSPARENT) -> void:
    label.clear()
    if color.a > 0:
        label.push_color(color)
    label.append_text(value)
    if color.a > 0:
        label.pop()
