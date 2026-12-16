extends "LocalizedFormats.gd"

const RichTextPatch := preload("RichTextPatch.gd")
const BONUS_SCENE := "res://Components/MasteryGuild/mastery_guild_bonus_view.tscn"
const CATEGORY_BUTTON := "res://Components/MasteryGuild/mastery_guild_category_button.tscn"
const CATEGORY_FORMATS := {
    "UnlockedContainer/HBoxContainer/VBoxContainer/PointsPerCompletionLabel": "+{0:N0} Points per completion",
}
# 本体のシーンで見出しの自動翻訳が無効になっている。
const TITLES := {
    "res://Components/MasteryGuild/mastery_guild_category_select.tscn":
        ^"MarginContainer/Control3/PanelContainer2/MarginContainer/Title",
    "res://Components/MasteryGuild/mastery_guild_menu.tscn":
        ^"HBoxContainer/SelectGuildContainer/MarginContainer/Control3/PanelContainer2/MarginContainer/Title",
}
const DESCRIPTION := ^"CustomDescription"
const INDEX_FILE := "MasteryGuildTextIndex.json"
const DESCRIPTION_COLOR := "[color=#E9DFC1]"

var _descriptions: Dictionary[RichTextLabel, RichTextPatch] = {}
var _sources_by_display: Dictionary[String, String] = {}
var _indexed := false


func _ready() -> void:
    super._ready()
    set_process(false)
    process_mode = Node.PROCESS_MODE_ALWAYS
    process_priority = 100


func _on_node_added(node: Node) -> void:
    super._on_node_added(node)
    if node.scene_file_path == BONUS_SCENE:
        _register_description.call_deferred(node.get_instance_id())


func _formats_for_scene(scene: String) -> Dictionary:
    return CATEGORY_FORMATS if scene == CATEGORY_BUTTON else {}


func _name_label_for_scene(scene: String) -> NodePath:
    return TITLES.get(scene, ^"")


func _register_description(id: int) -> void:
    var row := instance_from_id(id) as Control
    if row == null or not row.is_inside_tree():
        return
    var label := row.get_node_or_null(DESCRIPTION) as RichTextLabel
    if label == null or not label.bbcode_enabled or _descriptions.has(label):
        return
    if not _indexed:
        _index_sources()
    if _sources_by_display.is_empty():
        return
    var description := RichTextPatch.new(label)
    _descriptions[label] = description
    label.tree_exiting.connect(_unregister_description.bind(label), CONNECT_ONE_SHOT)
    _update_label(label, description, _is_japanese())
    set_process(true)


func _index_sources() -> void:
    _indexed = true
    var path: String = get_script().resource_path.get_base_dir().path_join(INDEX_FILE)
    var sources: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
    if sources is not Array:
        return
    var parser := RichTextLabel.new()
    parser.bbcode_enabled = true
    for source: String in sources:
        var text := source.trim_prefix(DESCRIPTION_COLOR).trim_suffix("[/color]") \
            if source.begins_with(DESCRIPTION_COLOR) else source
        RichTextPatch.write(parser, source)
        var display := parser.get_parsed_text()
        if not _sources_by_display.has(display):
            _sources_by_display[display] = source
        elif source.begins_with(DESCRIPTION_COLOR) and _sources_by_display[display] == text:
            # Keep the description color when the outer color tag is the only difference.
            _sources_by_display[display] = source
        elif _sources_by_display[display] != DESCRIPTION_COLOR + source + "[/color]":
            _sources_by_display[display] = ""
    parser.free()


func _process(_delta: float) -> void:
    var japanese := _is_japanese()
    for label in _descriptions:
        _update_label(label, _descriptions[label], japanese)


func _unregister_description(label: RichTextLabel) -> void:
    _update_label(label, _descriptions[label], false)
    _descriptions.erase(label)
    if _descriptions.is_empty():
        set_process(false)


func _update_label(label: RichTextLabel, description: RichTextPatch, japanese: bool) -> void:
    if japanese and not label.is_visible_in_tree():
        return
    description.refresh(label, japanese, _sources_by_display)
