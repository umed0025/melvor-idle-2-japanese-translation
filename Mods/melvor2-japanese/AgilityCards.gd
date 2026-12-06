extends Node

const Compatibility := preload("PatchCompatibility.gd")
const RichTextPatch := preload("RichTextPatch.gd")
const CARD_SCENE := "res://Entities/Agility/agility_location_select_view.tscn"
const ACTIVE_SCENE := "res://Entities/Agility/agility_active_view.tscn"
const COURSE_SCENE := "res://Entities/Agility/agility_course_view.tscn"
const TECHNIQUE_DESCRIPTION := ^"AgilityActionView/HBoxContainer/LeftContainer/VBoxContainer/TechniquesContainer/TechniquesMainContainer/Label"
const TECHNIQUE_SOURCE := "Level up your Agility Techniques to take on more difficult Obstacles and gain bonuses."
const TITLE_PATH := ^"UnlockedContainer/VBoxContainer/HeaderContainer/DisplayName"
const DESCRIPTION_PATH := ^"UnlockedContainer/VBoxContainer/Description"
const COURSE_DESCRIPTION_PATH := ^"UnlockedContainer/VBoxContainer2/ScrollContainer/VBoxContainer2/SelectedPathContainer/CourseDescriptionLabel"

const DESCRIPTIONS := {
    "Climbing Grounds": "Primary training grounds for Climbing",
    "Jumping Grounds": "Primary training grounds for Jumping",
    "Evading Grounds": "Primary training grounds for Evading",
    "Balancing Grounds": "Primary training grounds for Balancing",
    "Rappelling Grounds": "Primary training grounds for Rappelling",
    "Abyssal Vault": "The Abyssal Vault Escape",
    "The Sunken Tower": "Navigate the Sunken Tower",
    "Night Sprints": "Tough courses with speed-based rewards.",
    "Arenas": "Put your Techniques to the test in these risky Obstacle Courses and be rewarded with Tokens to spend.\n\n[b]An entry cost is required per attempt.[/b]",
    "Unique Trails": "[b]Unlock specialty content[/b] around the game by completing Unique Trails that gain access to hidden locations around Melvor.\n\n[b]Maps are required to be found prior to attempting.[/b]",
}
const COURSE_DESCRIPTIONS := [
    "Unlocks the [color=#FFD16D]Ashen Tree[/color] in Woodcutting which provide [color=#FFD16D]Ashen Logs[/color] used in various areas of the game.",
    "Unlocks the [color=#FFD16D]Dense Coal Rock[/color] in Mining which is a much more efficient source of [color=#FFD16D]Coal[/color].",
    "Unlocks the [color=#FFD16D]Torag Grounds[/color] Location in Hunting, allowing you to hunt [color=#FFD16D]Torag[/color] which drop materials for high-level gear.",
]

class Card:
    var title: Label
    var description: RichTextLabel
    var source_title := ""
    var written_title := ""
    var written_description := ""
    var original_wrap: TextServer.AutowrapMode = TextServer.AUTOWRAP_OFF
    var adjusted_wrap := false

class CourseDescription:
    var label: RichTextLabel
    var patch: RichTextPatch

var _cards: Dictionary[int, Card] = {}
var _technique_descriptions: Dictionary[int, Label] = {}
var _course_descriptions: Dictionary[int, CourseDescription] = {}
var _course_sources: Dictionary[String, String] = {}
var _refresh_timer: Timer
var _last_japanese := false
var game_directory := OS.get_executable_path().get_base_dir()


func _ready() -> void:
    if not Compatibility.supports_build(game_directory):
        return
    _refresh_timer = Timer.new()
    _refresh_timer.wait_time = 0.2
    _refresh_timer.process_mode = Node.PROCESS_MODE_ALWAYS
    _refresh_timer.timeout.connect(_refresh_visible_text)
    add_child(_refresh_timer)
    get_tree().node_added.connect(_on_node_added)


func _on_node_added(node: Node) -> void:
    if node.scene_file_path == CARD_SCENE:
        _register_card.call_deferred(node.get_instance_id())
    elif node.scene_file_path in [ACTIVE_SCENE, COURSE_SCENE]:
        _register_course_text.call_deferred(node.get_instance_id())


func _register_course_text(id: int) -> void:
    var node := instance_from_id(id) as Node
    if node == null or not node.is_inside_tree():
        return
    if node.scene_file_path == ACTIVE_SCENE:
        var description := node.get_node_or_null(TECHNIQUE_DESCRIPTION) as Label
        if description == null or description.text != TECHNIQUE_SOURCE or description.autowrap_mode != TextServer.AUTOWRAP_WORD:
            return
        _technique_descriptions[id] = description
    elif node.scene_file_path == COURSE_SCENE:
        var label := node.get_node_or_null(COURSE_DESCRIPTION_PATH) as RichTextLabel
        if label == null or not label.bbcode_enabled or _course_descriptions.has(id):
            return
        if _course_sources.is_empty():
            for source: String in COURSE_DESCRIPTIONS:
                _course_sources[source.replace("[color=#FFD16D]", "").replace("[/color]", "")] = source
        var description := CourseDescription.new()
        description.label = label
        description.patch = RichTextPatch.new(label)
        _course_descriptions[id] = description
        description.patch.refresh(label, _is_japanese(), _course_sources)
    else:
        return
    node.tree_exiting.connect(_unregister_course_text.bind(id), CONNECT_ONE_SHOT)
    _last_japanese = _is_japanese()
    _refresh_course_text(_last_japanese)
    if _refresh_timer.is_stopped():
        _refresh_timer.start()


func _refresh_course_text(japanese: bool) -> void:
    for description in _technique_descriptions.values():
        description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if japanese else TextServer.AUTOWRAP_WORD


func _unregister_course_text(id: int) -> void:
    if _technique_descriptions.has(id):
        _technique_descriptions[id].autowrap_mode = TextServer.AUTOWRAP_WORD
        _technique_descriptions.erase(id)
    if _course_descriptions.has(id):
        var description := _course_descriptions[id]
        description.patch.refresh(description.label, false, _course_sources)
        _course_descriptions.erase(id)
    _stop_refresh_if_unused()


func _register_card(id: int) -> void:
    var node := instance_from_id(id) as Node
    if node is not PanelContainer or not node.is_inside_tree() or node.scene_file_path != CARD_SCENE or _cards.has(id):
        return
    var title := node.get_node_or_null(TITLE_PATH) as Label
    var description := node.get_node_or_null(DESCRIPTION_PATH) as RichTextLabel
    if title == null or description == null or title.auto_translate_mode != Node.AUTO_TRANSLATE_MODE_DISABLED \
            or not description.bbcode_enabled:
        return
    var card := Card.new()
    card.title = title
    card.description = description
    _cards[id] = card
    node.tree_exiting.connect(_unregister_card.bind(id), CONNECT_ONE_SHOT)
    if _refresh_timer.is_stopped():
        _refresh_timer.start()
    _refresh_card(card, _is_japanese())


func _unregister_card(id: int) -> void:
    var card := _cards[id]
    _restore_card(card)
    _cards.erase(id)
    _stop_refresh_if_unused()


func _stop_refresh_if_unused() -> void:
    if _cards.is_empty() and _technique_descriptions.is_empty() \
            and _course_descriptions.is_empty() and is_instance_valid(_refresh_timer):
        _refresh_timer.stop()


func _is_japanese() -> bool:
    return TranslationServer.get_locale().get_slice("_", 0) == "ja"


func _refresh_visible_text() -> void:
    var japanese := _is_japanese()
    for card in _cards.values():
        _refresh_card(card, japanese)
    for description in _course_descriptions.values():
        description.patch.refresh(description.label, japanese, _course_sources)
    if japanese != _last_japanese:
        _refresh_course_text(japanese)
        _last_japanese = japanese


func _refresh_card(card: Card, japanese: bool) -> void:
    var title := card.title.text
    if title != card.written_title and title != card.source_title:
        _restore_wrap(card)
        card.source_title = title if DESCRIPTIONS.has(title) else ""
        card.written_title = ""
        card.written_description = ""
    if card.source_title.is_empty():
        return
    if not japanese:
        _restore_card(card)
        return
    if not card.title.is_visible_in_tree():
        return
    var translated_title := str(TranslationServer.translate(card.source_title))
    if title != translated_title:
        card.title.text = translated_title
        card.written_title = translated_title

    # The game appends BBCode, so the text property does not contain the displayed description.
    var source: String = DESCRIPTIONS[card.source_title]
    if source.is_empty() or card.description.get_parsed_text() != source.replace("[b]", "").replace("[/b]", ""):
        return
    var translation := str(TranslationServer.translate(source))
    if translation != source:
        if card.source_title in ["Arenas", "Unique Trails"] and not card.adjusted_wrap:
            card.original_wrap = card.description.autowrap_mode
            card.description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
            card.adjusted_wrap = true
        card.description.clear()
        card.description.append_text(translation)
        card.written_description = card.description.get_parsed_text()


func _restore_card(card: Card) -> void:
    if is_instance_valid(card.title) and not card.written_title.is_empty() and card.title.text == card.written_title:
        card.title.text = card.source_title
    if is_instance_valid(card.description) and not card.written_description.is_empty() and card.description.get_parsed_text() == card.written_description:
        card.description.clear()
        card.description.append_text(DESCRIPTIONS[card.source_title])
    _restore_wrap(card)
    card.written_title = ""
    card.written_description = ""


func _restore_wrap(card: Card) -> void:
    if card.adjusted_wrap and is_instance_valid(card.description) and card.description.autowrap_mode == TextServer.AUTOWRAP_WORD_SMART:
        card.description.autowrap_mode = card.original_wrap
    card.adjusted_wrap = false
