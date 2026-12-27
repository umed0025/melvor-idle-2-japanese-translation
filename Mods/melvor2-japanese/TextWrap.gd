extends Node

# These labels break lines only at spaces, so Japanese sentences run past the panel edge.
const Compatibility := preload("PatchCompatibility.gd")
const MODIFIERS := "res://Modifiers/modifier_values_view.tscn"
const MODIFIER_DEPTH := 5
const LABELS := {
    "res://Entities/Bank/item_info_panel.tscn": ^"MainContainer/ItemInfoView/VBoxContainer/ItemDescription",
    "res://Components/ArtisanAction/artisan_selected_recipe_container.tscn": ^"MarginContainer/PanelContainer/SelectedContainer/VBoxContainer/VBoxContainer/HBoxContainer3/VBoxContainer/HBoxContainer2/VBoxContainer2/RecipeDescription",
    "res://Entities/Cooking/cooking_selected_recipe_container.tscn": ^"PanelContainer/SelectedContainer/VBoxContainer/VBoxContainer/HBoxContainer3/VBoxContainer/HBoxContainer2/VBoxContainer2/RecipeDescription",
    "res://Entities/Herblore/herblore_selected_recipe_container.tscn": ^"MarginContainer/PanelContainer/SelectedContainer/VBoxContainer2/ScrollContainer/VBoxContainer/VBoxContainer/HBoxContainer3/VBoxContainer/HBoxContainer2/VBoxContainer/RecipeDescription",
    "res://Entities/Hunting/hunting_selected_recipe_container.tscn": ^"MarginContainer/PanelContainer/SelectedContainer/VBoxContainer/MarginContainer/ScrollContainer/VBoxContainer/VBoxContainer/HBoxContainer2/VBoxContainer/RecipeDescription",
    "res://Notifications/quest_step_progress_notification_v2.tscn": ^"PanelContainer2/VBoxContainer/VBoxContainer/PanelContainer/Body",
    "res://Tooltips/text_tooltip.tscn": ^"TextPanel/TextMargins/VBoxContainer/Text",
    "res://Tooltips/character_armour_tooltip.tscn": ^"TextPanel/TextMargins/VBoxContainer/Text",
    "res://Tooltips/character_ward_tooltip.tscn": ^"TextPanel/TextMargins/VBoxContainer/Text",
    "res://Tooltips/character_lifesteal_tooltip.tscn": ^"TextPanel/TextMargins/VBoxContainer/Text",
}

# Settings rows put the dropdown right after the description, with no gap. Japanese can break between any characters,
# so a line can fill the description to its edge and its last character runs under the dropdown.
const SETTINGS_DIRECTORY := "res://Settings/"
const DROPDOWN := "res://CustomControls/custom_dropdown.tscn"
# The same spacing the dropdown uses between its own parts.
const DROPDOWN_GAP := 12

var game_directory := OS.get_executable_path().get_base_dir()
var _labels: Dictionary[Control, bool] = {}
var _rows: Dictionary[HBoxContainer, bool] = {}


func _ready() -> void:
    if Compatibility.supports_build(game_directory):
        get_tree().node_added.connect(_on_node_added)


func _notification(what: int) -> void:
    if what == NOTIFICATION_TRANSLATION_CHANGED:
        for label in _labels:
            _update_wrap(label)
        for row in _rows:
            _update_gap(row)


func _on_node_added(node: Node) -> void:
    if LABELS.has(node.scene_file_path):
        _register_description.call_deferred(node.get_instance_id())
    elif node.scene_file_path == DROPDOWN:
        _register_row.call_deferred(node.get_instance_id())
    elif node is RichTextLabel and _is_modifier(node):
        _register(node)


# Modifiers with a condition are nested deeper. Labels without a minimum width could shrink to one character per line.
func _is_modifier(label: RichTextLabel) -> bool:
    if label.custom_minimum_size.x <= 0:
        return false
    var parent := label.get_parent()
    for depth in MODIFIER_DEPTH:
        if parent == null:
            return false
        if parent.scene_file_path == MODIFIERS:
            return true
        parent = parent.get_parent()
    return false


func _register_description(id: int) -> void:
    var scene := instance_from_id(id) as Node
    if scene != null and scene.is_inside_tree():
        _register(scene.get_node_or_null(LABELS[scene.scene_file_path]) as Control)


func _register(label: Control) -> void:
    if label == null or _labels.has(label) or label.get("autowrap_mode") != TextServer.AUTOWRAP_WORD:
        return
    _labels[label] = true
    label.tree_exiting.connect(_unregister.bind(label), CONNECT_ONE_SHOT)
    _update_wrap(label)


func _unregister(label: Control) -> void:
    label.set("autowrap_mode", TextServer.AUTOWRAP_WORD)
    _labels.erase(label)


func _update_wrap(label: Control) -> void:
    label.set("autowrap_mode", TextServer.AUTOWRAP_WORD_SMART if _is_japanese() else TextServer.AUTOWRAP_WORD)


func _register_row(id: int) -> void:
    var dropdown := instance_from_id(id) as Node
    if dropdown == null or not dropdown.is_inside_tree():
        return
    var row := dropdown.get_parent() as HBoxContainer
    if row == null or _rows.has(row) or row.owner == null or not row.owner.scene_file_path.begins_with(SETTINGS_DIRECTORY) \
            or row.get_node_or_null(^"VBoxContainer/Description") == null or row.has_theme_constant_override("separation"):
        return
    _rows[row] = true
    row.tree_exiting.connect(_unregister_row.bind(row), CONNECT_ONE_SHOT)
    _update_gap(row)


func _unregister_row(row: HBoxContainer) -> void:
    row.remove_theme_constant_override("separation")
    _rows.erase(row)


func _update_gap(row: HBoxContainer) -> void:
    if _is_japanese():
        row.add_theme_constant_override("separation", DROPDOWN_GAP)
    else:
        row.remove_theme_constant_override("separation")


func _is_japanese() -> bool:
    return TranslationServer.get_locale().get_slice("_", 0) == "ja"
