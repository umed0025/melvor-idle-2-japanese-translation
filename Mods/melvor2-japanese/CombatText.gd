extends "LocalizedFormats.gd"

const AREA_DIR := "res://Components/CombatAreas/"
const COMBAT_VIEW := "res://Entities/Combat/combat_active_view.tscn"
const AREA_HINT_PATH := ^"MarginContainer/VBoxContainer/PanelContainer/HBoxContainer2/HBoxContainer2/SelectLocationButton/SelectLocationTutorialArrowContainer/SelectCombatAreaTutorialArrow"
const AREA_HINT := "Select an Area to get started."
const LABELS := {
    "res://Entities/Combat/evasion_rating_row.tscn": ^"MarginContainer/EvasionRatingRow/EvasionName",
    AREA_DIR + "combat_area_button.tscn": ^"UnlockedContainer/VBoxContainer/HeaderContainer/HBoxContainer/HBoxContainer2/DisplayName",
}
const AVAILABLE := "{0:N0} Available"
const EFFECT_DIR := "res://Components/CombatEffects/"
const MAX_STACKS := {"VBoxContainer/MaxStacksLabel": "Stacks up to {0:N0} times."}
const FORMATS := {
    AREA_DIR + "combat_area_category_button.tscn": {
        "HBoxContainer/TextContainer/HBoxContainer/AvailableCount": AVAILABLE,
    },
    AREA_DIR + "select_combat_area_panel.tscn": {
        "VBoxContainer/Header/HBoxContainer/VBoxContainer/HBoxContainer/AvailableCount": AVAILABLE,
    },
    EFFECT_DIR + "damage_over_time_effect_description.tscn": {
        "VBoxContainer/ProcIntervalLabel": "Procs once every {0:F2}s",
        "VBoxContainer/DurationLabel": "Lasts for {0:F2}s",
        "VBoxContainer/MaxStacksLabel": "Stacks up to {0:N0} times.",
    },
    EFFECT_DIR + "active_damage_over_time_effect_description.tscn": MAX_STACKS,
    EFFECT_DIR + "stacking_effect_description.tscn": MAX_STACKS,
    EFFECT_DIR + "active_stacking_effect_description.tscn": MAX_STACKS,
    EFFECT_DIR + "attack_charging_effect_description.tscn": {
        "VBoxContainer/StacksRequiredLabel": "When at {0:N0} stacks:",
    },
    EFFECT_DIR + "active_attack_charging_effect_description.tscn": {
        "VBoxContainer/RequiredStacksLabel": "When at {0:N0} stacks:",
    },
}
var _area_hints: Dictionary[Control, bool] = {}


func _on_node_added(node: Node) -> void:
    super._on_node_added(node)
    if LABELS.has(node.scene_file_path):
        _enable_translation.call_deferred(node.get_instance_id())
    elif node.scene_file_path == COMBAT_VIEW:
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


func _enable_translation(id: int) -> void:
    var scene := instance_from_id(id) as Control
    if scene == null or not scene.is_inside_tree():
        return
    var label := scene.get_node_or_null(LABELS[scene.scene_file_path]) as Label
    if label != null and label.auto_translate_mode == Node.AUTO_TRANSLATE_MODE_DISABLED:
        label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_ALWAYS


func _formats_for_scene(scene: String) -> Dictionary:
    return FORMATS.get(scene, {})
