extends Node

# The output row wraps the item name at word breaks, and its icon grows with the row height.
# Japanese can break between any characters, so the name collapses to one character per line,
# the taller row widens the icon, and the narrower name keeps the row tall.
# In Japanese the icon keeps its 24 px size, as in the minimal output row.
const Compatibility := preload("PatchCompatibility.gd")
const ROW := "res://InfoTables/produces_item_row.tscn"
const MEDIA := ^"HBoxContainer/PanelContainer/MarginContainer/HBoxContainer/MarginContainer/ItemMedia"


class Original:
    var expand_mode: TextureRect.ExpandMode
    var size_flags_vertical: int


var game_directory := OS.get_executable_path().get_base_dir()
var _icons: Dictionary[TextureRect, Original] = {}


func _ready() -> void:
    if Compatibility.supports_build(game_directory):
        get_tree().node_added.connect(_on_node_added)


func _notification(what: int) -> void:
    if what == NOTIFICATION_TRANSLATION_CHANGED:
        for icon in _icons:
            _update(icon)


func _on_node_added(node: Node) -> void:
    if node.scene_file_path == ROW:
        _register.call_deferred(node.get_instance_id())


func _register(id: int) -> void:
    var row := instance_from_id(id) as Node
    if row == null or not row.is_inside_tree():
        return
    var icon := row.get_node_or_null(MEDIA) as TextureRect
    if icon == null or _icons.has(icon):
        return
    var original := Original.new()
    original.expand_mode = icon.expand_mode
    original.size_flags_vertical = icon.size_flags_vertical
    _icons[icon] = original
    icon.tree_exiting.connect(_unregister.bind(icon), CONNECT_ONE_SHOT)
    _update(icon)


func _unregister(icon: TextureRect) -> void:
    _restore(icon)
    _icons.erase(icon)


func _update(icon: TextureRect) -> void:
    if TranslationServer.get_locale().get_slice("_", 0) != "ja":
        _restore(icon)
        return
    icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER


func _restore(icon: TextureRect) -> void:
    var original := _icons[icon]
    icon.expand_mode = original.expand_mode
    icon.size_flags_vertical = original.size_flags_vertical
