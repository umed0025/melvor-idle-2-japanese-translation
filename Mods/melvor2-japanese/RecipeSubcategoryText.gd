extends "LocalizedFormats.gd"

# The game looks up recipe subcategory names without a translation context, and one of them shares its
# source text with a combat stat ("Armour"). ja.po translates the shared text as the stat, so the labels
# that show the subcategory switch to the translation with this context.
const CONTEXT := &"RecipeSubcategory"
const SOURCES: Array[String] = ["Armour"]
const SUBCATEGORY_VIEW := "res://Components/CraftingAction/recipe_subcategory_view.tscn"
const TITLE := ^"FoldablePanelContainer/PanelContainer/HBoxContainer/SubcategoryName"
const MASTERY_TASK := "res://Components/MasteryGuild/mastery_guild_task_view.tscn"
const GOAL_DESCRIPTION := ^"MainContainer/UpperMargins/HBoxContainer/VBoxContainer/GoalDescription"
# In the translated goal formats, the bold subcategory name is followed by one of these.
const GOAL_NAME_SUFFIXES: Array[String] = ["に属する", "を作"]


class Replacement:
    var original := ""
    var applied := ""


var _titles: Dictionary[Label, Replacement] = {}
var _goals: Dictionary[RichTextLabel, Replacement] = {}


func _ready() -> void:
    super._ready()
    set_process(false)
    process_mode = Node.PROCESS_MODE_ALWAYS
    process_priority = 100


func _on_node_added(node: Node) -> void:
    super._on_node_added(node)
    if node.scene_file_path in [SUBCATEGORY_VIEW, MASTERY_TASK]:
        _watch.call_deferred(node.get_instance_id())


func _watch(id: int) -> void:
    var scene := instance_from_id(id) as Control
    if scene == null or not scene.is_inside_tree():
        return
    var label: Control
    if scene.scene_file_path == SUBCATEGORY_VIEW:
        label = scene.get_node_or_null(TITLE) as Label
    else:
        label = scene.get_node_or_null(GOAL_DESCRIPTION) as RichTextLabel
    if label == null:
        return
    var labels: Dictionary = _goals if label is RichTextLabel else _titles
    if labels.has(label):
        return
    labels[label] = Replacement.new()
    label.tree_exiting.connect(_unwatch.bind(label), CONNECT_ONE_SHOT)
    set_process(true)


func _unwatch(label: Control) -> void:
    if label is RichTextLabel:
        _goals.erase(label)
    else:
        _titles.erase(label)
    if _titles.is_empty() and _goals.is_empty():
        set_process(false)


func _process(_delta: float) -> void:
    var japanese := _is_japanese()
    for label in _titles:
        _update(label, _titles[label], japanese, _localize_title)
    for label in _goals:
        _update(label, _goals[label], japanese, _localize_goal)


func _update(label: Control, state: Replacement, japanese: bool, localize: Callable) -> void:
    var current: String = label.get("text")
    if not japanese:
        if not state.applied.is_empty() and current == state.applied:
            label.set("text", state.original)
        state.applied = ""
    elif current != state.applied and label.is_visible_in_tree():
        var localized: String = localize.call(current)
        if localized != current:
            state.original = current
            state.applied = localized
            label.set("text", localized)


# The title holds the source text, which the label translates when drawn.
func _localize_title(current: String) -> String:
    return _subcategory_name(current) if SOURCES.has(current) else current


# The goal description holds the translated text with the name already filled in.
func _localize_goal(current: String) -> String:
    var text := current
    for source in SOURCES:
        var shared := str(TranslationServer.translate(source))
        var name := _subcategory_name(source)
        if shared == source or name == source:
            continue
        for suffix in GOAL_NAME_SUFFIXES:
            text = text.replace("[b]%s[/b]%s" % [shared, suffix], "[b]%s[/b]%s" % [name, suffix])
    return text


func _subcategory_name(source: String) -> String:
    return str(TranslationServer.translate(source, CONTEXT))
