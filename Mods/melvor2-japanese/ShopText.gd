extends Node

const Compatibility := preload("PatchCompatibility.gd")
const RichTextPatch := preload("RichTextPatch.gd")
const PURCHASE_SCENE := "res://Entities/Shop/shop_purchase_view.tscn"
const DESCRIPTION := ^"VBoxContainer/VBoxContainer/ScrollContainer/VBoxContainer/DescriptionContainer/Description"
const BASE_PACKAGE := "res://Data/Packages/MelvorBase.json"
const FARMING_CATEGORY := "MelvorBase:FarmingUpgrades"

var game_directory := OS.get_executable_path().get_base_dir()
var _descriptions: Dictionary[RichTextLabel, RichTextPatch] = {}
var _sources_by_display: Dictionary[String, String] = {}
var _farming_sources: Dictionary[String, bool] = {}
var _timer: Timer


func _ready() -> void:
    if not Compatibility.supports_build(game_directory):
        return
    _timer = Timer.new()
    _timer.wait_time = 0.2
    _timer.process_mode = Node.PROCESS_MODE_ALWAYS
    _timer.timeout.connect(_refresh)
    add_child(_timer)
    get_tree().node_added.connect(_on_node_added)


func _index_sources() -> void:
    var data := JSON.parse_string(FileAccess.get_file_as_string(BASE_PACKAGE)) as Dictionary
    if data == null:
        return
    var objects: Dictionary = data.get("Objects", {})
    var farming_subcategories: Dictionary[String, bool] = {}
    for entry: Dictionary in objects.get("ShopSubcategory", []):
        if entry.get("Category") == FARMING_CATEGORY:
            farming_subcategories["MelvorBase:" + entry["Id"]] = true
    var seen: Dictionary[String, bool] = {}
    var parser := RichTextLabel.new()
    parser.bbcode_enabled = true
    for purchase: Dictionary in objects.get("ShopPurchase", []):
        var value: Variant = purchase.get("Description")
        if value is not String or value.is_empty():
            continue
        var source: String = value
        if farming_subcategories.has(purchase.get("Subcategory", "")):
            _farming_sources[source] = true
        if seen.has(source):
            continue
        seen[source] = true
        RichTextPatch.write(parser, source)
        var display := parser.get_parsed_text()
        # Different BBCode can produce the same text. Leave such labels as the game rendered them.
        _sources_by_display[display] = "" if _sources_by_display.has(display) else source
    parser.free()


func _on_node_added(node: Node) -> void:
    if node.scene_file_path == PURCHASE_SCENE:
        _register.call_deferred(node.get_instance_id())


func _register(id: int) -> void:
    var node := instance_from_id(id) as Control
    if node == null or not node.is_inside_tree():
        return
    var label := node.get_node_or_null(DESCRIPTION) as RichTextLabel
    if label == null or not label.bbcode_enabled or _descriptions.has(label):
        return
    if _sources_by_display.is_empty():
        _index_sources()
    var description := RichTextPatch.new(label)
    _descriptions[label] = description
    label.tree_exiting.connect(_unregister.bind(label), CONNECT_ONE_SHOT)
    _refresh_label(label, description, _is_japanese())
    if _timer.is_stopped():
        _timer.start()


func _unregister(label: RichTextLabel) -> void:
    _refresh_label(label, _descriptions[label], false)
    _descriptions.erase(label)
    if _descriptions.is_empty() and is_instance_valid(_timer):
        _timer.stop()


func _is_japanese() -> bool:
    return TranslationServer.get_locale().get_slice("_", 0) == "ja"


func _refresh() -> void:
    var japanese := _is_japanese()
    for label in _descriptions:
        _refresh_label(label, _descriptions[label], japanese)


func _refresh_label(label: RichTextLabel, description: RichTextPatch, japanese: bool) -> void:
    var displayed: Variant = description.candidate(label, japanese)
    if displayed == null:
        return
    var source := _sources_by_display.get(displayed, "") as String
    var wrap := TextServer.AUTOWRAP_ARBITRARY if _farming_sources.has(source) else TextServer.AUTOWRAP_WORD_SMART
    description.apply(label, source, wrap)
