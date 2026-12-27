extends "LocalizedFormats.gd"

const AREA_DIR := "res://Components/CombatAreas/"
const COMBAT_VIEW := "res://Entities/Combat/combat_active_view.tscn"
const AREA_HINT_PATH := ^"MarginContainer/VBoxContainer/PanelContainer/HBoxContainer2/HBoxContainer2/SelectLocationButton/SelectLocationTutorialArrowContainer/SelectCombatAreaTutorialArrow"
const AREA_HINT := "Select an Area to get started."
const LABELS := {
    "res://Entities/Combat/evasion_rating_row.tscn": ^"MarginContainer/EvasionRatingRow/EvasionName",
    AREA_DIR + "combat_area_button.tscn": ^"UnlockedContainer/VBoxContainer/HeaderContainer/HBoxContainer/HBoxContainer2/DisplayName",
}
var _area_hints: Dictionary[Control, bool] = {}


func _on_node_added(node: Node) -> void:
    super._on_node_added(node)
    if node.scene_file_path == COMBAT_VIEW:
        _register_area_hint.call_deferred(node.get_instance_id())


func _notification(what: int) -> void:
    super._notification(what)
    if what == NOTIFICATION_TRANSLATION_CHANGED:
        for hint in _area_hints:
            _update_area_hint(hint)


func _register_area_hint(id: int) -> void:
    var view := instance_from_id(id) as Control
    if view == null or not view.is_inside_tree():
        return
    var hint := view.get_node_or_null(AREA_HINT_PATH) as Control
    if hint == null or _area_hints.has(hint) or hint.get("InstructionText") != AREA_HINT \
            or not hint.has_method("SetInstructions"):
        return
    _area_hints[hint] = true
    hint.tree_exiting.connect(_remove_area_hint.bind(hint), CONNECT_ONE_SHOT)
    _update_area_hint(hint)


func _remove_area_hint(hint: Control) -> void:
    _area_hints.erase(hint)


func _update_area_hint(hint: Control) -> void:
    var text := str(TranslationServer.translate(AREA_HINT)) if _is_japanese() else AREA_HINT
    hint.call("SetInstructions", text)


func _name_label_for_scene(scene: String) -> NodePath:
    return LABELS.get(scene, ^"")
