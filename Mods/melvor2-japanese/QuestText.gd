extends Node

const Compatibility := preload("PatchCompatibility.gd")
const RichTextPatch := preload("RichTextPatch.gd")
const QUEST_DIR := "res://Entities/Quests/"
const LOADING_SCREEN := "res://LoadingScreens/loading_screen.tscn"
const SELECTED_QUEST := QUEST_DIR + "selected_quest_view.tscn"
const NPC_POPUP := QUEST_DIR + "create_custom_npc_popup.tscn"
const CONDITIONS_VIEW := QUEST_DIR + "visual_quest_conditions_view.tscn"
const BACKSTORY := ^"MarginContainer/PanelContainer/MarginContainer/VBoxContainer/HBoxContainer/NPCIconContainer/CharacterNameContainer/VBoxContainer/PanelContainer/ScrollContainer/BackstoryLabel"
const CONDITIONS_LISTS := ["RequiredCustomConditionsList", "RecommendedCustomConditionsList"]
const NO_BACKSTORY := "No backstory yet for this NPC."
const SYNOPSIS := ^"SelectedQuestInfoContainer/VBoxContainer2/VBoxContainer/QuestSynopsis"
const QUEST_NAME := ^"SelectedQuestInfoContainer/VBoxContainer2/HBoxContainer/VBoxContainer/QuestName"
const DIALOGUE_BODY := ^"MarginContainer/PanelContainer/HBoxContainer/VBoxContainer/Dialogue"
const SYSTEM_DIALOGUE := QUEST_DIR + "system_dialogue_container.tscn"
# The quest screen and the quest tooltip both show the step description in this scene.
const STEP_TASK := QUEST_DIR + "quest_step_task_view.tscn"
const STEP_DESCRIPTION := ^"TasksPanelContainer/VBoxContainer/TaskUnlockedContainer/HBoxContainer/TaskTitle"
const PLAYER_DIALOGUE := QUEST_DIR + "player_dialogue_container.tscn"
const DIALOGUE_PATHS := {
    QUEST_DIR + "npc_dialogue_container.tscn": DIALOGUE_BODY,
    PLAYER_DIALOGUE: DIALOGUE_BODY,
    SYSTEM_DIALOGUE: ^"PanelContainer/TextLabel",
}
const INDEX_FILE := "QuestTextIndex.json"

class Synopsis:
    # Null for a step description, which is matched against every step template.
    var title: Label
    var original := ""
    var written := ""

class RichText:
    var is_condition := false
    var patch: RichTextPatch

var _synopses: Dictionary[Label, Synopsis] = {}
var _wrap_modes: Dictionary[Control, int] = {}
var _player_alignments: Dictionary[RichTextLabel, int] = {}
var _rich_texts: Dictionary[RichTextLabel, RichText] = {}
var _templates: Dictionary = {}
var _step_templates: Array[Array] = []
var _condition_sources: Dictionary[String, String] = {}
var _backstory_sources: Dictionary[String, String] = {}
var _index_loader := Thread.new()
var _index_requested := false
var _index_finished := false
var _name_tags := RegEx.create_from_string("\\[(?:Player|Companion) Name\\]")
var _condition_tags := RegEx.create_from_string("\\[/?(?:color(?:=[^\\]]+)?|b|u)\\]")
var _timer: Timer
var game_directory := OS.get_executable_path().get_base_dir()


func _ready() -> void:
    if not Compatibility.supports_build(game_directory):
        return
    _timer = Timer.new()
    _timer.wait_time = 0.2
    _timer.process_mode = Node.PROCESS_MODE_ALWAYS
    _timer.timeout.connect(_refresh)
    add_child(_timer)
    get_tree().node_added.connect(_node_added)


func _node_added(node: Node) -> void:
    var scene := node.scene_file_path
    if scene == LOADING_SCREEN and not _index_requested:
        _watch_loading_screen.call_deferred(node.get_instance_id())
    elif scene == SELECTED_QUEST or scene == STEP_TASK or scene == NPC_POPUP or DIALOGUE_PATHS.has(scene):
        _register.call_deferred(node.get_instance_id(), scene)
    elif node is RichTextLabel and _is_custom_condition(node):
        _register.call_deferred(node.get_instance_id(), CONDITIONS_VIEW)


func _watch_loading_screen(id: int) -> void:
    var screen := instance_from_id(id) as Control
    if screen == null or not screen.is_inside_tree() or screen.scene_file_path != LOADING_SCREEN:
        return
    var animation := screen.get_node_or_null("LoadingAnimation") as AnimationPlayer
    if animation == null or not animation.has_animation("show"):
        return
    if screen.is_visible_in_tree():
        _preload_after_frame()
    else:
        screen.visibility_changed.connect(_watch_loading_screen.bind(id), CONNECT_ONE_SHOT)


func _preload_after_frame() -> void:
    await get_tree().process_frame
    if DisplayServer.get_name() != "headless":
        await RenderingServer.frame_post_draw
    if is_inside_tree():
        _start_index_load()


func _exit_tree() -> void:
    if _index_loader.is_started():
        _index_loader.wait_to_finish()


func _is_custom_condition(label: Node) -> bool:
    var list := label.get_parent()
    if list is not VBoxContainer or list.name not in CONDITIONS_LISTS:
        return false
    var section := list.get_parent()
    var view := section.get_parent() if section != null else null
    return view is VBoxContainer and view.scene_file_path == CONDITIONS_VIEW


func _register(id: int, scene: String) -> void:
    var node := instance_from_id(id) as Node
    if node == null or not node.is_inside_tree():
        return
    if scene == CONDITIONS_VIEW:
        if node is not RichTextLabel or not _is_custom_condition(node) or not node.get("bbcode_enabled"):
            return
    elif node.scene_file_path != scene:
        return
    var body: Control
    if scene == SELECTED_QUEST:
        if node is not PanelContainer:
            return
        var label := node.get_node_or_null(SYNOPSIS) as Label
        var title := node.get_node_or_null(QUEST_NAME) as Label
        if label == null or title == null or label.auto_translate_mode != Node.AUTO_TRANSLATE_MODE_DISABLED:
            return
        var synopsis := Synopsis.new()
        synopsis.title = title
        _synopses[label] = synopsis
        body = label
    elif scene == STEP_TASK:
        if node is not VBoxContainer:
            return
        # The game replaces the name tags before the label translates the text, so the translation lookup fails.
        var label := node.get_node_or_null(STEP_DESCRIPTION) as Label
        if label == null:
            return
        _synopses[label] = Synopsis.new()
        body = label
    elif scene == NPC_POPUP or scene == CONDITIONS_VIEW:
        if scene == NPC_POPUP and node is not PanelContainer:
            return
        var rich_label := node.get_node_or_null(BACKSTORY) as RichTextLabel if scene == NPC_POPUP else node as RichTextLabel
        if rich_label == null:
            return
        var text := RichText.new()
        text.is_condition = scene == CONDITIONS_VIEW
        text.patch = RichTextPatch.new(rich_label, Color("#E9DFC1") if text.is_condition else Color.TRANSPARENT)
        _rich_texts[rich_label] = text
        body = rich_label
    else:
        if scene == SYSTEM_DIALOGUE:
            if node is not MarginContainer:
                return
        elif node is not HBoxContainer:
            return
        var dialogue := node.get_node_or_null(DIALOGUE_PATHS[scene]) as RichTextLabel
        if dialogue != null and scene == PLAYER_DIALOGUE:
            _player_alignments[dialogue] = dialogue.horizontal_alignment
        body = dialogue
    if body == null:
        return
    _wrap_modes[body] = body.get("autowrap_mode")
    if body is Label or _rich_texts.has(body):
        body.visibility_changed.connect(_refresh_visible.bind(body), CONNECT_DEFERRED)
    body.tree_exiting.connect(_unregister.bind(body), CONNECT_ONE_SHOT)
    if _timer.is_stopped():
        _timer.start()
    _refresh_control(body, _is_japanese())


func _unregister(body: Control) -> void:
    var refresh_visible := _refresh_visible.bind(body)
    if body.visibility_changed.is_connected(refresh_visible):
        body.visibility_changed.disconnect(refresh_visible)
    _refresh_control(body, false)
    if body is Label:
        _synopses.erase(body)
    elif body is RichTextLabel:
        _rich_texts.erase(body)
        _player_alignments.erase(body as RichTextLabel)
    _wrap_modes.erase(body)
    if _wrap_modes.is_empty() and is_instance_valid(_timer):
        _timer.stop()


func _refresh_visible(body: Control) -> void:
    if is_instance_valid(body) and _wrap_modes.has(body) and body.is_visible_in_tree():
        _refresh_control(body, _is_japanese())


func _is_japanese() -> bool:
    return TranslationServer.get_locale().get_slice("_", 0) == "ja"


func _refresh() -> void:
    var japanese := _is_japanese()
    for body in _wrap_modes:
        _refresh_control(body, japanese)


func _refresh_control(body: Control, japanese: bool) -> void:
    var wrap := TextServer.AUTOWRAP_WORD_SMART if japanese else _wrap_modes[body]
    if body.get("autowrap_mode") != wrap:
        body.set("autowrap_mode", wrap)
    var label := body as Label
    if label == null:
        var text := body as RichTextLabel
        if _player_alignments.has(text):
            _refresh_player_alignment(text, japanese)
        if _rich_texts.has(text):
            _refresh_rich_text(text, _rich_texts[text], japanese)
        return

    var synopsis := _synopses[label]
    if label.text != synopsis.written:
        synopsis.original = label.text
        synopsis.written = ""
    if not japanese:
        if not synopsis.written.is_empty():
            label.text = synopsis.original
            synopsis.written = ""
        return
    if synopsis.original.is_empty() or not synopsis.written.is_empty() or not label.is_visible_in_tree():
        return
    var localized := str(TranslationServer.translate(synopsis.original))
    if localized == synopsis.original:
        localized = _translate_step(synopsis.original) if synopsis.title == null else _translate_template(synopsis.title.text, synopsis.original)
    if localized != synopsis.original:
        label.text = localized
        synopsis.written = localized


# The game right-aligns the player's lines, counting lines before the label has a width, so wrapped Japanese
# lines stay right-aligned with a ragged left edge.
func _refresh_player_alignment(label: RichTextLabel, japanese: bool) -> void:
    var alignment: int = HORIZONTAL_ALIGNMENT_LEFT if japanese else _player_alignments[label]
    if label.horizontal_alignment != alignment:
        label.horizontal_alignment = alignment


func _translate_template(title: String, source: String) -> String:
    _prepare_index()
    return _apply_template(_templates[title], source) if _templates.has(title) else source


func _translate_step(source: String) -> String:
    _prepare_index()
    for entry in _step_templates:
        var localized := _apply_template(entry, source)
        if localized != source:
            return localized
    return source


func _apply_template(entry: Array, source: String) -> String:
    var match_result: RegExMatch = entry[1].search(source)
    if match_result == null:
        return source
    var template: String = entry[0]
    var localized := str(TranslationServer.translate(template))
    if localized == template:
        return source
    var names := {}
    for index in entry[2].size():
        names[entry[2][index]] = match_result.get_string(index + 1)
    var result := ""
    var offset := 0
    for token in _name_tags.search_all(localized):
        var tag := token.get_string()
        if not names.has(tag):
            return source
        result += localized.substr(offset, token.get_start() - offset) + names[tag]
        offset = token.get_end()
    for tag in names:
        if not localized.contains(tag):
            return source
    return result + localized.substr(offset)


func _refresh_rich_text(label: RichTextLabel, state: RichText, japanese: bool) -> void:
    var parsed: Variant = state.patch.candidate(label, japanese)
    if parsed == null or parsed.is_empty():
        return
    _prepare_index()
    var sources := _condition_sources if state.is_condition else _backstory_sources
    state.patch.apply(label, sources.get(parsed, ""))


func _start_index_load() -> void:
    if _index_requested:
        return
    _index_requested = true
    var path: String = get_script().resource_path.get_base_dir().path_join(INDEX_FILE)
    if _index_loader.start(_read_index.bind(path), Thread.PRIORITY_LOW) != OK:
        push_warning("Cannot start the quest text index loader.")


static func _read_index(path: String) -> Dictionary:
    if not FileAccess.file_exists(path):
        return {}
    var index = JSON.parse_string(FileAccess.get_file_as_string(path))
    if index is Dictionary and index.get("backstories") is Array \
            and index.get("conditions") is Array and index.get("templates") is Dictionary:
        return index
    return {}


func _prepare_index() -> void:
    if _index_finished:
        return
    var index: Dictionary
    if _index_loader.is_started():
        index = _index_loader.wait_to_finish()
    else:
        var path: String = get_script().resource_path.get_base_dir().path_join(INDEX_FILE)
        index = _read_index(path)
        _index_requested = true
    _index_finished = true
    _backstory_sources[NO_BACKSTORY] = NO_BACKSTORY
    if index.is_empty():
        push_warning("Cannot read the quest text index: " + INDEX_FILE)
        return
    for story: String in index["backstories"]:
        _backstory_sources[story] = story
    for condition: String in index["conditions"]:
        _condition_sources[_condition_tags.sub(condition, "", true)] = condition
    for title: String in index["templates"]:
        var entry := _template_entry(index["templates"][title])
        if not entry.is_empty():
            _templates[title] = entry
    for step: String in index.get("steps", []):
        var entry := _template_entry(step)
        if not entry.is_empty():
            _step_templates.append(entry)


func _template_entry(description: String) -> Array:
    var pattern := "(?s)\\A"
    var names: Array[String] = []
    var offset := 0
    for token in _name_tags.search_all(description):
        pattern += _literal(description.substr(offset, token.get_start() - offset)) + "(.*?)"
        names.append(token.get_string())
        offset = token.get_end()
    pattern += _literal(description.substr(offset)) + "\\z"
    var regex := RegEx.create_from_string(pattern)
    return [description, regex, names] if regex != null else []


func _literal(text: String) -> String:
    return "\\Q" + text.replace("\\E", "\\E\\\\E\\Q") + "\\E"
