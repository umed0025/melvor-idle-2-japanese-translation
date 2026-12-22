extends "LocalizedFormats.gd"

const DIR := "res://Entities/Ranching/"
const ENCLOSURE_STATS := "MarginContainer/MarginContainer/AnimalsContainer/StatsPanelContainer/StatsContainer/"
const ANIMAL_STATS := "VBoxContainer/HBoxContainer/VBoxContainer/StatsContainer/"
const FORMATS := {
    "res://Components/Milestones/single_milestone_view.tscn": {
        "HBoxContainer/VBoxContainer/LevelRequirement": "Level {0:N0}",
    },
    DIR + "ranching_enclosure_view.tscn": {
        ENCLOSURE_STATS + "HBoxContainer/AvgHappiness": "Happiness: {0:P0}",
        ENCLOSURE_STATS + "HBoxContainer2/AvgHunger": "Hunger: {0:P0}",
        ENCLOSURE_STATS + "HBoxContainer3/AvgSafety": "Comfort: {0:P0}",
        ENCLOSURE_STATS + "HBoxContainer4/AvgSatisfaction": "Satisfaction: {0:P0}",
    },
    DIR + "ranching_animal_breakdown.tscn": {
        ANIMAL_STATS + "HBoxContainer2/HappinessValue": "Happiness: {0:P0}",
        ANIMAL_STATS + "HBoxContainer3/HungerValue": "Hunger: {0:P0}",
        ANIMAL_STATS + "HBoxContainer4/SafetyValue": "Comfort: {0:P0}",
        ANIMAL_STATS + "HBoxContainer5/SatisfactionValue": "Satisfaction: {0:P0}",
    },
}
const ACTION := DIR + "ranching_action_view.tscn"
const CHECKLIST_ROW := DIR + "satisfaction_checklist_entry_view.tscn"
const ANIMAL_DETAILS := DIR + "ranching_animal_details_view.tscn"
const DETAIL_LABELS := [^"VBoxContainer5/EatsLabel", ^"VBoxContainer3/ProducesLabel", ^"VBoxContainer4/TreatsLabel"]
const DETAIL_INDEX := "RanchingTextIndex.json"
const DETAIL_ROW := "[img height=1.25em]%s[/img] %s x %s"
const GRANTS := "RanchingLandView/RanchingLandOverview/ScrollContainer/VBoxContainer/EnclosureBuiltContainer/GrantsPanelContainer/VBoxContainer/GrantsLabel"
const XP_TOTAL := "[img height=1.25em]{0}[/img] [b][color=green]+{1:N0}[/color] Ranching Skill XP[/b]"
const XP_SINGLE := "[img height=1.25em]{0}[/img] {1}: {2:N0}"
const ANIMAL_ICONS := "res://Assets/Skills/AnimalHusbandry/Variants/"
const RANCHING_ICON := "res://Assets/Skills/AnimalHusbandry/AnimalHusbandry.png"
const TREAT := "{0} (Treat)"
# The native XP label exposes the parsed text, without the icons.
const ANIMALS := {
    "Chickens": "Chicken", "Sheep": "Sheep", "Cows": "Cow", "Pigs": "Pig", "Bees": "Bee",
    "Silkworms": "Silkworm", "Mealworms": "Mealworm", "Elk": "Elk", "Wolves": "Wolf",
    "Green Dragons": "Green Dragon", "Blue Dragons": "Blue Dragon", "Red Dragons": "Red Dragon",
    "Black Dragons": "Black Dragon", "Caribou": "Caribou", "Topaz Golems": "Topaz Golem",
    "Sapphire Golems": "Sapphire Golem", "Ruby Golems": "Ruby Golem", "Emerald Golems": "Emerald Golem",
    "Diamond Golems": "Diamond Golem", "Jadestone Golems": "Jadestone Golem",
}

var _grants: Dictionary[RichTextLabel, Dictionary] = {}
var _treats: Dictionary[Label, Dictionary] = {}
var _details: Dictionary[RichTextLabel, Dictionary] = {}
var _items: Dictionary
var _timer: Timer
# The Japanese PO puts U+00A0 after icons, and \s matches only ASCII spaces here.
var _xp_total_pattern := RegEx.create_from_string("^[\\s\\x{00A0}]*(?:牧畜スキルXP \\+([0-9,]+)|\\+([0-9,]+) Ranching Skill XP)")
var _xp_row_pattern := RegEx.create_from_string("^[\\s\\x{00A0}]+([A-Za-z][A-Za-z ]*): ([0-9,]+)")
var _detail_row_pattern := RegEx.create_from_string("^  (.+?) x ([0-9][0-9,]*)(?: \\(\\+(-?[0-9][0-9,]*%)\\))?(?=  |$)")


func _formats_for_scene(scene: String) -> Dictionary:
    return FORMATS.get(scene, {})


func _on_node_added(node: Node) -> void:
    super._on_node_added(node)
    if node.scene_file_path in [ACTION, CHECKLIST_ROW, ANIMAL_DETAILS]:
        _register_dynamic.call_deferred(node.get_instance_id())


func _register_dynamic(id: int) -> void:
    var node := instance_from_id(id) as Control
    if node == null or not node.is_inside_tree():
        return
    if node.scene_file_path == ACTION:
        var label := node.get_node_or_null(GRANTS) as RichTextLabel
        if label == null or not label.bbcode_enabled or _grants.has(label):
            return
        _grants[label] = {}
        label.tree_exiting.connect(_remove_grants.bind(label), CONNECT_ONE_SHOT)
        _update_grants(label, _is_japanese())
    elif node.scene_file_path == CHECKLIST_ROW:
        var label := node.get_node_or_null("Description") as Label
        if label == null or _treats.has(label):
            return
        _treats[label] = {}
        label.tree_exiting.connect(_remove_treat.bind(label), CONNECT_ONE_SHOT)
        _update_treat(label, _is_japanese())
    else:
        if _items.is_empty():
            var path: String = get_script().resource_path.get_base_dir().path_join(DETAIL_INDEX)
            var index: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
            if index is not Dictionary:
                return
            _items = index
        for path: NodePath in DETAIL_LABELS:
            var label := node.get_node_or_null(path) as RichTextLabel
            if label == null or not label.bbcode_enabled or _details.has(label):
                continue
            _details[label] = {}
            label.tree_exiting.connect(_remove_detail.bind(label), CONNECT_ONE_SHOT)
            _update_detail(label, _is_japanese())
    if _timer == null:
        _timer = Timer.new()
        _timer.wait_time = 0.2
        _timer.process_mode = Node.PROCESS_MODE_ALWAYS
        _timer.timeout.connect(_refresh)
        add_child(_timer)
    if _timer.is_stopped():
        _timer.start()


func _refresh() -> void:
    var japanese := _is_japanese()
    for label in _grants:
        _update_grants(label, japanese)
    for label in _treats:
        _update_treat(label, japanese)
    for label in _details:
        _update_detail(label, japanese)


func _remove_grants(label: RichTextLabel) -> void:
    _update_grants(label, false)
    _grants.erase(label)
    _stop_if_unused()


func _remove_treat(label: Label) -> void:
    _update_treat(label, false)
    _treats.erase(label)
    _stop_if_unused()


func _remove_detail(label: RichTextLabel) -> void:
    _update_detail(label, false)
    _details.erase(label)
    _stop_if_unused()


func _stop_if_unused() -> void:
    if _grants.is_empty() and _treats.is_empty() and _details.is_empty() and is_instance_valid(_timer):
        _timer.stop()


func _update_detail(label: RichTextLabel, japanese: bool) -> void:
    if japanese and not label.is_visible_in_tree():
        return
    var shown := label.get_parsed_text()
    var current := _details[label]
    if not current.is_empty() and shown == current.written:
        if not japanese:
            _render_detail(label, current.rows, false)
            _details[label] = {}
        return
    _details[label] = {}
    if not japanese or shown.is_empty():
        return
    var rows: Array[Array] = []
    var remaining := shown
    while not remaining.is_empty():
        var row := _detail_row_pattern.search(remaining)
        if row == null or not _items.has(row.get_string(1)):
            return
        rows.append([row.get_string(1), row.get_string(2), row.get_string(3)])
        remaining = remaining.substr(row.get_end())
    _render_detail(label, rows, true)
    _details[label] = {"rows": rows, "written": label.get_parsed_text()}


func _render_detail(label: RichTextLabel, rows: Array[Array], japanese: bool) -> void:
    label.clear()
    for row in rows:
        var name := str(TranslationServer.translate(row[0])) if japanese else str(row[0])
        var text := DETAIL_ROW % [_items[row[0]], name, row[1]]
        if not row[2].is_empty():
            text += " ([color=green]+%s[/color])" % row[2]
        _append_row(label, text)


func _update_grants(label: RichTextLabel, japanese: bool) -> void:
    var shown := label.get_parsed_text()
    var current := _grants[label]
    if not current.is_empty() and shown == current.written:
        if not japanese:
            _render_grants(label, current, false)
            _grants[label] = {}
        return
    _grants[label] = {}
    if not japanese or not label.is_visible_in_tree():
        return
    current = _read_grants(shown)
    if not current.is_empty():
        _render_grants(label, current, true)
        current.written = label.get_parsed_text()
        _grants[label] = current


func _read_grants(shown: String) -> Dictionary:
    var total := _xp_total_pattern.search(shown)
    if total == null:
        return {}
    var remaining := shown.substr(total.get_end())
    var rows: Array[Array] = []
    while not remaining.is_empty():
        var row := _xp_row_pattern.search(remaining)
        if row == null or not ANIMALS.has(row.get_string(1)):
            return {}
        rows.append([row.get_string(1), row.get_string(2)])
        remaining = remaining.substr(row.get_end())
    if rows.is_empty():
        return {}
    return {"total": total.get_string(1) + total.get_string(2), "rows": rows}


func _render_grants(label: RichTextLabel, data: Dictionary, japanese: bool) -> void:
    var total := str(TranslationServer.translate(XP_TOTAL))
    label.clear()
    _append_row(label, total.replace("{0}", RANCHING_ICON).replace("{1:N0}", data.total))
    for row: Array in data.rows:
        var singular: String = ANIMALS[row[0]]
        var icon := ANIMAL_ICONS + singular.replace(" ", "") + "Adult.png"
        var name := str(TranslationServer.translate_plural(singular, row[0], 2, &"RanchingAnimal")) if japanese else str(row[0])
        var line := XP_SINGLE.replace("{0}", icon).replace("{1}", name).replace("{2:N0}", row[1])
        _append_row(label, line)


func _append_row(label: RichTextLabel, text: String) -> void:
    label.push_paragraph(HORIZONTAL_ALIGNMENT_LEFT)
    label.append_text(text)
    label.pop()


func _update_treat(label: Label, japanese: bool) -> void:
    var current := _treats[label]
    if not current.is_empty() and label.text == current.written:
        if not japanese:
            var format := str(TranslationServer.translate(TREAT))
            label.text = format.replace("{0}", current.name)
            _treats[label] = {}
        return
    _treats[label] = {}
    if not japanese:
        return
    var format := str(TranslationServer.translate(TREAT))
    for template in [format, TREAT]:
        var before: String = template.get_slice("{0}", 0)
        var after: String = template.get_slice("{0}", 1)
        if after.is_empty() or not label.text.begins_with(before) or not label.text.ends_with(after):
            continue
        var name := label.text.trim_prefix(before).trim_suffix(after)
        var translated := str(TranslationServer.translate(name))
        if translated != name:
            label.text = format.replace("{0}", translated)
            _treats[label] = {"name": name, "written": label.text}
        return
