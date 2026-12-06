extends Node

const Compatibility := preload("PatchCompatibility.gd")
const LOGIN_FORM := "res://CloudMenus/login_form_view.tscn"
const HELP_PATH := ^"PanelContainer2/HBoxContainer/Label2"
const HELP_SOURCE := "If you already registered to Melvor Cloud via Melvor Idle, you can use those details to login here."
const FAILURE_SOURCE := "Login failed."

var game_directory := OS.get_executable_path().get_base_dir()
var _original_wrap: Dictionary[Label, TextServer.AutowrapMode] = {}
var _applied_errors: Dictionary[Label, String] = {}


func _ready() -> void:
    set_process(false)
    if Compatibility.supports_build(game_directory):
        get_tree().node_added.connect(_on_node_added)


func _on_node_added(node: Node) -> void:
    if node.scene_file_path == LOGIN_FORM:
        _register.call_deferred(node.get_instance_id())


func _register(id: int) -> void:
    var form := instance_from_id(id) as Control
    if form == null or not form.is_inside_tree():
        return
    var help := form.get_node_or_null(HELP_PATH) as Label
    if help == null or help.text != HELP_SOURCE or _original_wrap.has(help):
        return
    _original_wrap[help] = help.autowrap_mode
    help.tree_exiting.connect(_unregister.bind(help), CONNECT_ONE_SHOT)
    _update_wrap(help)
    var error := form.get_node_or_null(^"ErrorLabel") as Label
    if error != null:
        _applied_errors[error] = ""
        error.tree_exiting.connect(_unregister_error.bind(error), CONNECT_ONE_SHOT)
        set_process(true)


func _notification(what: int) -> void:
    if what == NOTIFICATION_TRANSLATION_CHANGED:
        for help in _original_wrap:
            _update_wrap(help)


func _update_wrap(help: Label) -> void:
    help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if _is_japanese() else _original_wrap[help]


func _unregister(help: Label) -> void:
    help.autowrap_mode = _original_wrap[help]
    _original_wrap.erase(help)


func _process(_delta: float) -> void:
    var japanese := _is_japanese()
    for error in _applied_errors:
        var applied := _applied_errors[error]
        if not applied.is_empty() and error.text != applied:
            _applied_errors[error] = ""
        # The game's failure label disables automatic translation and assigns the server message directly.
        if japanese and error.text == FAILURE_SOURCE:
            var translated := str(TranslationServer.translate(FAILURE_SOURCE))
            if translated != FAILURE_SOURCE:
                _applied_errors[error] = translated
                error.text = translated
        elif not japanese and not applied.is_empty() and error.text == applied:
            error.text = FAILURE_SOURCE
            _applied_errors[error] = ""


func _unregister_error(error: Label) -> void:
    var applied := _applied_errors[error]
    if not applied.is_empty() and error.text == applied:
        error.text = FAILURE_SOURCE
    _applied_errors.erase(error)
    if _applied_errors.is_empty():
        set_process(false)


func _is_japanese() -> bool:
    return TranslationServer.get_locale().get_slice("_", 0) == "ja"
