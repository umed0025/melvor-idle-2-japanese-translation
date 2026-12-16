extends Node

const Compatibility := preload("PatchCompatibility.gd")

var game_directory := OS.get_executable_path().get_base_dir()
var _labels: Dictionary[Control, LabelFormat] = {}


class LabelFormat:
    var original: String
    var applied: String

    func _init(source: String) -> void:
        original = source
        applied = source


func _ready() -> void:
    if Compatibility.supports_build(game_directory):
        get_tree().node_added.connect(_on_node_added)


func _notification(what: int) -> void:
    if what == NOTIFICATION_TRANSLATION_CHANGED:
        for label in _labels:
            _update_format(label, _is_japanese())


func _on_node_added(node: Node) -> void:
    if node.scene_file_path.is_empty():
        return
    if not _formats_for_scene(node.scene_file_path).is_empty():
        _register.call_deferred(node.get_instance_id())
    if not _name_label_for_scene(node.scene_file_path).is_empty():
        _enable_translation.call_deferred(node.get_instance_id())


func _enable_translation(id: int) -> void:
    var scene := instance_from_id(id) as Control
    if scene == null or not scene.is_inside_tree():
        return
    var label := scene.get_node_or_null(_name_label_for_scene(scene.scene_file_path)) as Label
    if label != null and label.auto_translate_mode == Node.AUTO_TRANSLATE_MODE_DISABLED:
        label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_ALWAYS


func _register(id: int) -> void:
    var panel := instance_from_id(id) as Control
    if panel == null or not panel.is_inside_tree():
        return
    var formats := _formats_for_scene(panel.scene_file_path)
    for path: String in formats:
        var label := panel.get_node_or_null(path) as Control
        var source: String = formats[path]
        if label == null or _labels.has(label) or label.get(_format_property()) != source:
            continue
        _labels[label] = LabelFormat.new(source)
        label.tree_exiting.connect(_unregister.bind(label), CONNECT_ONE_SHOT)
        _update_format(label, _is_japanese())


func _unregister(label: Control) -> void:
    _update_format(label, false)
    _labels.erase(label)


func _is_japanese() -> bool:
    return TranslationServer.get_locale().get_slice("_", 0) == "ja"


func _update_format(label: Control, japanese: bool) -> void:
    var state := _labels[label]
    var property := _format_property()
    var current: Variant = label.get(property)
    if current != state.original and current != state.applied:
        return
    state.applied = str(TranslationServer.translate(state.original)) if japanese else state.original
    if current != state.applied:
        label.set(property, state.applied)


func _format_property() -> StringName:
    return &"FormatString"


func _formats_for_scene(_scene: String) -> Dictionary:
    return {}


func _name_label_for_scene(_scene: String) -> NodePath:
    return ^""
