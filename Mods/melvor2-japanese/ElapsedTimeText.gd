extends "LocalizedFormats.gd"

const OFFLINE_LABEL := "res://Entities/OfflineProgress/offline_snapshot_label_double.tscn"
const OFFLINE_MESSAGE := "res://Entities/OfflineProgress/offline_snapshot_label.tscn"
const ANIMAL_DETAILS := "res://Entities/Ranching/ranching_animal_details_view.tscn"
const LIVES_FOR_FORMAT := "Lives for [b]{0:numbertime(ms):auto noless}[/b]"
const LIVES_FOR_FIELD := "{0:numbertime(ms):auto noless}"
const PAUSE_OPTIONS := "res://GameMenus/PauseOverlay/pause_menu_options.tscn"
const SAVE_INFO := "res://MainMenu/save_info_view.tscn"
const STATISTIC := "res://Components/Statistics/value_statistic_view.tscn"
const MASTERY_TASK := "res://Components/MasteryGuild/mastery_guild_task_view.tscn"
const EVENT := "res://EventLog/single_event_view.tscn"
const TRACKER_DIR := "res://Components/Trackers/"
const TRACKER_FOOTER := TRACKER_DIR + "tracker_component_footer_view.tscn"
const TRACKER_EXPERIENCE := TRACKER_DIR + "tracker_experience_view.tscn"
const TRACKER_BANK := TRACKER_DIR + "tracker_bank_view.tscn"
const TRACKER_GAIN_LOSS := TRACKER_DIR + "gain_loss_info_view.tscn"
const PERIOD_HEADING := "Select Tracking Period"
const FARMING_RECIPE := "res://Entities/Farming/farming_selected_recipe_view.tscn"
const FARMING_TIMES := {
    "SelectedContainer/VBoxContainer/ModifiersWhenGrownContainer/VBoxContainer/GrownIntervalLabel":
        ["Lasts [b]{0:numbertime(ms)}[/b] after growing.", "{0:numbertime(ms)}"],
    "SelectedContainer/VBoxContainer/RegrowContainer/VBoxContainer/HBoxContainer/HBoxContainer2/RegrowInterval":
        ["Regrow Interval: [b]{0:numbertime(ms):auto abbr noless:}[/b]", "{0:numbertime(ms):auto abbr noless:}"],
}
const BONFIRE_TIMES := "TopPanel/TopContainer/UnlockedContainer/TimeAvailableContainer/PanelContainer2/TimeContainer/"
const BONFIRE_LOGS := "MiddleContainer/VBoxContainer/HBoxContainer/"
const ANIMAL_BREAKDOWN := "VBoxContainer/HBoxContainer/VBoxContainer/"
const RANCHING_LAND := "RanchingLandView/RanchingLandOverview/ScrollContainer/VBoxContainer/EnclosureBuiltContainer/"
const PET_OBTAINED_INFO := "PanelContainer/Control/MainContainer/MarginContainer/PanelContainer/MarginContainer/VBoxContainer/ObtainedInfoContainer/"
const ENCLOSURE_FOOD :="MarginContainer/EnclosureView/ScrollContainer/HBoxContainer/VBoxContainer3/EnclosureManagementContent3/FoodManagementDetailsContainer/"
# Labels whose whole text is a duration, or a translated sentence that still contains an English duration.
const DURATION_LABELS := {
    "res://Entities/Farming/farming_plot_non_empty_container.tscn": ["OptionsContainer/TimerProgressBar/VBoxContainer/TimeRemaining"],
    FARMING_RECIPE: ["SelectedContainer/VBoxContainer/HBoxContainer2/IntervalContainer/Interval"],
    "res://Entities/Firemaking/firemaking_bonfire_view.tscn": [
        BONFIRE_TIMES + "TimeLeft",
        BONFIRE_TIMES + "MaxTime",
        BONFIRE_LOGS + "HBoxContainer/TimePerLogLabel",
        BONFIRE_LOGS + "HBoxContainer2/TimeAddedLabel",
    ],
    "res://Entities/Ranching/ranching_animal_breakdown.tscn": [
        ANIMAL_BREAKDOWN + "HBoxContainer3/VBoxContainer/AdultIn",
        ANIMAL_BREAKDOWN + "DeadIn",
    ],
    "res://Entities/Ranching/ranching_action_view.tscn": [
        RANCHING_LAND + "MaintenancePanelContainer/VBoxContainer/HBoxContainer5/MaintenanceInLabel",
        RANCHING_LAND + "GrantsPanelContainer/VBoxContainer/HBoxContainer3/GrantsInLabel",
    ],
    "res://Entities/Ranching/ranching_enclosure_view.tscn": [
        ENCLOSURE_FOOD + "FoodContainer/HBoxContainer/NextConsumeIn",
        ENCLOSURE_FOOD + "VBoxContainer/HBoxContainer/NextTreatIn",
        ENCLOSURE_FOOD + "VBoxContainer2/HBoxContainer/NextProduceIn",
    ],
    "res://Entities/Ranching/ranching_item_output_overview.tscn": ["VBoxContainer/HBoxContainer/EatInLabel"],
    "res://Entities/Ranching/ranching_total_food_view.tscn": ["VBoxContainer/HBoxContainer/EatInLabel"],
    "res://Entities/Ranching/ranching_total_produces_view.tscn": ["VBoxContainer/HBoxContainer3/ProducesInLabel"],
    "res://Entities/Ranching/ranching_total_treats_view.tscn": ["VBoxContainer/HBoxContainer2/TreatInLabel"],
    "res://Components/CombatLootHistory/enemy_history_panel.tscn": ["VBoxContainer/HeaderContainer/TimeSpentContainer/TimeSpent"],
    "res://Components/ThievingLootHistory/thieving_history_panel.tscn": [
        "VBoxContainer/TimeSpentContainer/TimeSpent",
        "VBoxContainer/TimeSpentStealingContainer/TimeSpentStealing",
        "VBoxContainer/TimeSpentStunnedContainer/TimeSpentStunned",
    ],
    "res://Components/RareEvents/rare_events_view.tscn": ["CurrentEventContainer/ChargesLeftContainer/ChargesLeft"],
    "res://Modals/rare_event_observed_modal.tscn":
        ["PanelContainer/MainContainer/BodyContainer/VBoxContainer/VBoxContainer/TimedEventChargesContainer/TimedEventCharges"],
    "res://MainMenu/save_timestamp_view.tscn": ["Timestamp"],
    "res://Modals/pet_located_modal.tscn": [
        PET_OBTAINED_INFO + "ObtainedTrainingTimeLabel",
        PET_OBTAINED_INFO + "ObtainedCharacterAgeLabel",
    ],
}
# The plot timer is a 64px clock texture, and the Japanese units are wider than "2h 29m 54s".
const PLOT_TIMER := {
    "res://Entities/Farming/farming_plot_non_empty_container.tscn":
        ["OptionsContainer/TimerProgressBar/VBoxContainer/TimeRemaining", "OptionsContainer/TimerProgressBar"],
}
const MIN_FIT_FONT_SIZE := 10
const LEVEL_SPIN_BOX := "PanelContainer/ExperienceContainer/TimeToLevelContainer/HBoxContainer/LevelContainer/LevelSpinBox"
const LEVEL_FORMAT := "Level %d"
# The neighbouring current level label uses this text, so the goal reads the same way.
const LEVEL_LABEL_FORMAT := "Level {0:n0}"
const INTERVAL_FORMATS := {
    "res://StatDisplays/interval_display.tscn": {".": "{0:F2}s"},
    "res://StatDisplays/interval_range_display.tscn": {".": "{0:F2}s - {1:F2}s"},
}
const SAVE_TIMES := "MainMarginContainer/PanelContainer/MarginContainer/MainContainer/LastSaveMainContainer/VBoxContainer/"
const PAUSE_LABELS := [
    SAVE_TIMES + "LastLocalSavedContainer/LastSavedTime",
    SAVE_TIMES + "LastCloudSavedContainer/LastCloudSavedTime",
]
const OFFLINE_FORMAT := "[center][b]You were away for {0:numbertime(ms):auto}[/b][/center]"
const OFFLINE_FIELD := "{0:numbertime(ms):auto}"
const SAVE_FORMAT := "{0:time:days seconds short} ago"
const SAVE_FIELD := "{0:time:days seconds short}"
const PROGRESS_FORMAT := "Last progressed: {0:numbertime(s):auto abbr} ago"
const PROGRESS_FIELD := "{0:numbertime(s):auto abbr}"
const EVENT_TIME_FORMAT := "{0:numbertime(s):auto abbr} ago"
const EVENT_OFFLINE_FORMAT := "You were offline for [b]{0:numbertime(ms):auto}[/b]"
const VALUE_FIELD := "{0}"
const UNITS := {"day": "日", "hour": "時間", "minute": "分", "second": "秒"}
const SHORT_UNITS := {"d": "日", "h": "時間", "m": "分", "s": "秒"}
const LESS_THAN := "less than "

var _time_labels: Dictionary[Control, TimeLabel] = {}
var _period_options: Dictionary[OptionButton, Dictionary] = {}
var _level_spin_boxes: Dictionary[SpinBox, String] = {}
var _short_duration := RegEx.create_from_string("^[0-9]+[dhms](?: [0-9]+[dhms])*$")
var _kill_time_duration := RegEx.create_from_string("(?<=\\])(?<duration>[^\\[\\]]+)以内\\[/color\\]に")
var _inactive_duration := RegEx.create_from_string(
    "オフラインで訓練中、\\[b\\]\\[color=white\\](?<duration>[^\\[\\]]+)\\[/color\\]\\[/b\\]の間は何もしていませんでした"
)
var _bbcode_tag := RegEx.create_from_string("\\[/?[a-z]+(?:[= ][^\\]]*)?\\]")
var _activity_duration := RegEx.create_from_string("\\[b\\](?<duration>[^\\[\\]]+)\\[/b\\]実行中$")
var _level_duration := RegEx.create_from_string("^あと\\[b\\](?<duration>[^\\[\\]]+)\\[/b\\]で$")
var _depletion_duration := RegEx.create_from_string("^(?:(?<item>.+?)が)?なくなるまで(?<duration>.+)$")
var _trailing_seconds := RegEx.create_from_string("(?<=日|時間|分)[0-9]+秒$")
# Since v0.11.9-alpha.1 the game can write the units from the PO itself, but SmartFormat joins them with spaces.
var _japanese_duration := RegEx.create_from_string(
    "^[0-9][0-9.,]*(?:週間|週|日|時間|分|ミリ秒|秒)(?: [0-9][0-9.,]*(?:週間|週|日|時間|分|ミリ秒|秒))*(?:未満)?$"
)
var _embedded_duration := RegEx.create_from_string(
    "(?<![A-Za-z0-9.])(?:less than 1(?: (?:day|hour|minute|second)|[dhms])|>999d|[0-9]+(?:\\.[0-9]+)? (?:day|hour|minute|second)s?"
    + "(?: [0-9]+ (?:day|hour|minute|second)s?)*|[0-9]+[dhms](?: [0-9]+[dhms])*"
    + "|[0-9]+(?:週間|週|日|時間|分|ミリ秒|秒)(?: [0-9]+(?:週間|週|日|時間|分|ミリ秒|秒))+)(?![A-Za-z0-9])"
)


class TimeLabel:
    var source := ""
    var field := ""
    var abbreviated := true
    var pattern: RegEx
    var embedded := false
    var fit_width_of: Control
    var settings: LabelSettings
    var font_size := 0
    # The game fills the label with append_text(), which leaves the text property unchanged.
    var appended := false
    var unmatched := ""
    var original := ""
    var applied := ""


func _ready() -> void:
    super._ready()
    set_process(false)
    process_mode = Node.PROCESS_MODE_ALWAYS
    process_priority = 100


func _formats_for_scene(scene: String) -> Dictionary:
    return INTERVAL_FORMATS.get(scene, {})


func _format_property() -> StringName:
    return &"IntervalFormat"


func _on_node_added(node: Node) -> void:
    super._on_node_added(node)
    for path: String in DURATION_LABELS.get(node.scene_file_path, []):
        _track_embedded(node.get_node_or_null(path) as Control)
    if PLOT_TIMER.has(node.scene_file_path):
        var label := node.get_node_or_null(PLOT_TIMER[node.scene_file_path][0]) as Label
        if label != null and _time_labels.has(label):
            _time_labels[label].fit_width_of = node.get_node_or_null(PLOT_TIMER[node.scene_file_path][1]) as Control
    match node.scene_file_path:
        OFFLINE_LABEL:
            if node is RichTextLabel and node.get("FormatString") == OFFLINE_FORMAT:
                _track_format(node, OFFLINE_FORMAT, OFFLINE_FIELD)
        PAUSE_OPTIONS:
            for path: String in PAUSE_LABELS:
                var label := node.get_node_or_null(path) as Label
                if label != null and label.auto_translate_mode == Node.AUTO_TRANSLATE_MODE_DISABLED:
                    _track_format(label, SAVE_FORMAT, SAVE_FIELD)
        SAVE_INFO:
            _track_generated(node.get_node_or_null(^"Center/PanelContainer/TrainingContainer/ActiveAction") as RichTextLabel, _activity_duration)
        STATISTIC:
            _track_format(node.get_node_or_null(^"Row/Value") as Label, VALUE_FIELD, VALUE_FIELD, false)
        MASTERY_TASK:
            _track_format(node.get_node_or_null(^"MainContainer/LastProgressLabel") as Label, PROGRESS_FORMAT, PROGRESS_FIELD)
            var goal_path := ^"MainContainer/UpperMargins/HBoxContainer/VBoxContainer/GoalDescription"
            _track_generated(node.get_node_or_null(goal_path) as RichTextLabel, _kill_time_duration)
        OFFLINE_MESSAGE:
            _track_generated(node.get_node_or_null(^"BodyContainer/CenterText") as RichTextLabel, _inactive_duration)
        ANIMAL_DETAILS:
            _track_appended(node.get_node_or_null(^"VBoxContainer/VBoxContainer/LivesForLabel") as RichTextLabel, LIVES_FOR_FORMAT, LIVES_FOR_FIELD)
        EVENT:
            _track_format(node.get_node_or_null(^"EventPanel/VBoxContainer/HBoxContainer2/EventTime") as Label, EVENT_TIME_FORMAT, PROGRESS_FIELD)
            _track_format(node.get_node_or_null(^"EventPanel/VBoxContainer/EventBody") as RichTextLabel, EVENT_OFFLINE_FORMAT, OFFLINE_FIELD)
        TRACKER_EXPERIENCE:
            var level_path := ^"PanelContainer/ExperienceContainer/TimeToLevelContainer/HBoxContainer/LevelContainer/TimeToLevelMargins/TimeToLevel"
            _track_generated(node.get_node_or_null(level_path) as RichTextLabel, _level_duration)
            _track_level_spin_box(node.get_node_or_null(LEVEL_SPIN_BOX) as SpinBox)
        TRACKER_BANK:
            var depletion_path := ^"PanelContainer/HBoxContainer/MarginContainer/VBoxContainer/TimeUntilDepletionLabel"
            _track_generated(node.get_node_or_null(depletion_path) as Label, _depletion_duration)
        TRACKER_GAIN_LOSS:
            _track_generated(node.get_node_or_null(^"DepleteLabel") as Label, _depletion_duration)
        FARMING_RECIPE:
            for path: String in FARMING_TIMES:
                var label := node.get_node_or_null(path) as RichTextLabel
                if label != null and label.get("FormatString") == FARMING_TIMES[path][0]:
                    _track_format(label, FARMING_TIMES[path][0], FARMING_TIMES[path][1])
        TRACKER_FOOTER:
            var options_path := ^"HBoxContainer/HBoxContainer/PanelContainer/HBoxContainer/TimePeriodContainer/TimePeriodOptions"
            _track_period_options(node.get_node_or_null(options_path) as OptionButton)


func _track_format(label: Control, source: String, field: String, abbreviated := true) -> void:
    var state := TimeLabel.new()
    state.source = source
    state.field = field
    state.abbreviated = abbreviated
    _track(label, state)


func _track_generated(label: Control, pattern: RegEx) -> void:
    var state := TimeLabel.new()
    state.pattern = pattern
    _track(label, state)


func _track_appended(label: RichTextLabel, source: String, field: String) -> void:
    var state := TimeLabel.new()
    state.source = source
    state.field = field
    state.appended = true
    _track(label, state)


func _track_embedded(label: Control) -> void:
    var state := TimeLabel.new()
    state.embedded = true
    _track(label, state)


func _track(label: Control, state: TimeLabel) -> void:
    if label == null or _time_labels.has(label):
        return
    _time_labels[label] = state
    label.tree_exiting.connect(_untrack.bind(label), CONNECT_ONE_SHOT)
    set_process(true)


func _untrack(label: Control) -> void:
    _time_labels.erase(label)
    _stop_if_unused()


func _track_period_options(options: OptionButton) -> void:
    if options == null or _period_options.has(options):
        return
    _period_options[options] = {}
    options.tree_exiting.connect(_untrack_period_options.bind(options), CONNECT_ONE_SHOT)
    set_process(true)


func _track_level_spin_box(spin_box: SpinBox) -> void:
    if spin_box == null or _level_spin_boxes.has(spin_box):
        return
    _level_spin_boxes[spin_box] = ""
    spin_box.tree_exiting.connect(_untrack_level_spin_box.bind(spin_box), CONNECT_ONE_SHOT)
    set_process(true)


# Shrinks the font down to MIN_FIT_FONT_SIZE, and drops the trailing seconds if the text is still wider.
# The plot timer sets its size in LabelSettings, so the smaller size goes into a copy of those settings.
func _fit_to_width(label: Label, text: String, state: TimeLabel) -> String:
    if state.font_size == 0:
        state.settings = label.label_settings
        state.font_size = state.settings.font_size if state.settings != null else label.get_theme_font_size(&"font_size")
    var font := state.settings.font if state.settings != null and state.settings.font != null else label.get_theme_font(&"font")
    var width := state.fit_width_of.size.x
    var size := state.font_size
    var text_width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
    if width > 0 and text_width > width:
        size = maxi(MIN_FIT_FONT_SIZE, floori(size * width / text_width))
        var seconds := _trailing_seconds.search(text)
        if seconds != null and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > width:
            text = text.left(seconds.get_start())
    _set_font_size(label, state, size)
    return text


func _set_font_size(label: Label, state: TimeLabel, size: int) -> void:
    if state.settings != null:
        if size == state.font_size:
            label.label_settings = state.settings
        elif label.label_settings == state.settings or label.label_settings.font_size != size:
            var settings := state.settings.duplicate() as LabelSettings
            settings.font_size = size
            label.label_settings = settings
    elif size == state.font_size:
        label.remove_theme_font_size_override(&"font_size")
    else:
        label.add_theme_font_size_override(&"font_size", size)


func _untrack_level_spin_box(spin_box: SpinBox) -> void:
    _update_level_spin_box(spin_box, false)
    _level_spin_boxes.erase(spin_box)
    _stop_if_unused()


func _update_level_spin_box(spin_box: SpinBox, japanese: bool) -> void:
    var applied := _level_spin_boxes[spin_box]
    if japanese:
        if spin_box.format == LEVEL_FORMAT:
            var label_format := str(TranslationServer.translate(LEVEL_LABEL_FORMAT))
            if label_format != LEVEL_LABEL_FORMAT and label_format.count("{0:n0}") == 1 and not label_format.contains("%"):
                var localized := label_format.replace("{0:n0}", "%d")
                spin_box.format = localized
                _level_spin_boxes[spin_box] = localized
    elif not applied.is_empty():
        if spin_box.format == applied:
            spin_box.format = LEVEL_FORMAT
        _level_spin_boxes[spin_box] = ""


func _untrack_period_options(options: OptionButton) -> void:
    _update_period_options(options, false)
    _period_options.erase(options)
    _stop_if_unused()


func _stop_if_unused() -> void:
    if _time_labels.is_empty() and _period_options.is_empty() and _level_spin_boxes.is_empty():
        set_process(false)


func _process(_delta: float) -> void:
    var japanese := _is_japanese()
    for label in _time_labels:
        var state := _time_labels[label]
        var current: String = (label as RichTextLabel).get_parsed_text() if state.appended else label.get("text")
        if not japanese:
            if not state.applied.is_empty() and current == state.applied:
                _write_text(label, state, state.original)
            state.applied = ""
            if state.font_size != 0:
                _set_font_size(label as Label, state, state.font_size)
            state.unmatched = ""
        elif label.is_visible_in_tree() and current != state.applied and current != state.unmatched:
            _update_time_label(label, current, state)
    for options in _period_options:
        _update_period_options(options, japanese)
    for spin_box in _level_spin_boxes:
        _update_level_spin_box(spin_box, japanese)


func _update_period_options(options: OptionButton, japanese: bool) -> void:
    if japanese and not options.is_visible_in_tree():
        return
    var entries: Dictionary = _period_options[options]
    for index in entries.keys():
        if index >= options.item_count:
            entries.erase(index)
    for index in options.item_count:
        var current := options.get_item_text(index)
        if entries.has(index) and current == entries[index][1]:
            if not japanese:
                options.set_item_text(index, entries[index][0])
                entries.erase(index)
            continue
        entries.erase(index)
        if japanese:
            var localized := str(TranslationServer.translate(current)) if current == PERIOD_HEADING else _translate_duration(current)
            if not localized.is_empty() and localized != current:
                options.set_item_text(index, localized)
                entries[index] = [current, localized]


func _update_time_label(label: Control, current: String, state: TimeLabel) -> void:
    var localized: String
    if state.embedded:
        # Placeholder texts in the scenes, such as "Eat in 6h", are translated by the PO when drawn.
        var translated_by_po := label.can_auto_translate() and label.tr(current) != current
        localized = current if translated_by_po else _localize_embedded_durations(current)
        if localized == current:
            localized = ""
        else:
            state.original = current
    elif state.pattern != null:
        localized = _localize_generated_text(current, state.pattern)
        if localized == current:
            localized = ""
        else:
            state.original = current
    elif state.appended:
        localized = _localize_appended_text(current, state)
    else:
        localized = _localize_formatted_text(current, state)
    if not localized.is_empty() and state.fit_width_of != null:
        localized = _fit_to_width(label as Label, localized, state)
    if localized.is_empty():
        state.unmatched = current
    else:
        _write_text(label, state, localized)
        state.applied = (label as RichTextLabel).get_parsed_text() if state.appended else localized


func _write_text(label: Control, state: TimeLabel, text: String) -> void:
    if state.appended:
        var rich_text := label as RichTextLabel
        rich_text.clear()
        rich_text.append_text(text)
    else:
        label.set("text", text)


# Reads the duration from the displayed text, and returns the translated format with BBCode for append_text().
func _localize_appended_text(current: String, state: TimeLabel) -> String:
    var format := str(TranslationServer.translate(state.source))
    if format == state.source or not format.contains(state.field):
        return ""
    var duration := _get_duration(current, _bbcode_tag.sub(format, "", true), state.field)
    var translated := _translate_duration(duration)
    if translated.is_empty():
        return ""
    state.original = format.replace(state.field, duration)
    return format.replace(state.field, translated)


func _localize_formatted_text(current: String, state: TimeLabel) -> String:
    var format := str(TranslationServer.translate(state.source))
    if (format == state.source and state.source != state.field) or not format.contains(state.field):
        return ""
    var duration := _get_duration(current, state.source, state.field)
    if duration.is_empty():
        duration = _get_duration(current, format, state.field)
    var translated := _translate_duration(duration, state.abbreviated)
    if translated.is_empty():
        return ""
    state.original = state.source.replace(state.field, duration)
    return format.replace(state.field, translated)


func _localize_generated_text(current: String, pattern: RegEx) -> String:
    var match := pattern.search(current)
    if match == null:
        return current
    var duration := _translate_duration(match.get_string("duration"))
    var text := current
    if not duration.is_empty():
        text = current.substr(0, match.get_start("duration")) + duration + current.substr(match.get_end("duration"))
    if match.get_names().has("item") and match.get_start("item") >= 0:
        var name := match.get_string("item")
        var translated := str(TranslationServer.translate(name))
        if translated == name:
            translated = str(TranslationServer.translate_plural(name, name, 1, &"PluralName"))
        text = text.substr(0, match.get_start("item")) + translated + text.substr(match.get_end("item"))
    return text


func _localize_embedded_durations(current: String) -> String:
    var text := ""
    var start := 0
    for match in _embedded_duration.search_all(current):
        var duration := match.get_string()
        var translated := "999日超" if duration == ">999d" else _translate_duration(duration)
        text += current.substr(start, match.get_start() - start) + (duration if translated.is_empty() else translated)
        start = match.get_end()
    return text + current.substr(start)


func _get_duration(text: String, format: String, field: String) -> String:
    var parts := format.split(field, true, 1)
    if text.begins_with(parts[0]) and text.ends_with(parts[1]):
        return text.trim_prefix(parts[0]).trim_suffix(parts[1])
    return ""


func _translate_duration(duration: String, abbreviated := true) -> String:
    if _japanese_duration.search(duration) != null:
        return duration.replace(" ", "")
    # The game shows times under the smallest unit as "less than 1m" or "less than 1 second".
    if duration.begins_with(LESS_THAN):
        var limit := _translate_duration(duration.trim_prefix(LESS_THAN), abbreviated)
        return "" if limit.is_empty() else limit + "未満"
    if abbreviated and _short_duration.search(duration) != null:
        var result := ""
        for part in duration.split(" ", false):
            result += part.left(-1) + SHORT_UNITS[part.right(1)]
        return result
    var parts := duration.split(" ", false)
    if parts.size() % 2 != 0:
        return ""
    var translated := ""
    for index in range(0, parts.size(), 2):
        var amount := parts[index]
        var unit: String = UNITS.get(parts[index + 1].trim_suffix("s"), "")
        if not amount.is_valid_float() or unit.is_empty():
            return ""
        translated += amount + unit
    return translated
