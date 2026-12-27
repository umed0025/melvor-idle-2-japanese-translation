extends "LocalizedFormats.gd"

# 本体のシーンで自動翻訳が無効になっているが、C# が英語の名前をそのまま入れる欄。
const LABELS := {
    "res://Entities/Herblore/herblore_selected_recipe_container.tscn": ^"MarginContainer/PanelContainer/SelectedContainer/VBoxContainer2/ScrollContainer/VBoxContainer/VBoxContainer/HBoxContainer3/VBoxContainer/VBoxContainer/HBoxContainer/RecipeName",
    "res://Entities/Thieving/thieving_location_select_view.tscn": ^"UnlockedContainer/VBoxContainer/HeaderContainer/DisplayName",
    "res://Notifications/quest_step_progress_notification_v2.tscn": ^"PanelContainer2/VBoxContainer/VBoxContainer/VBoxContainer/Title",
    "res://Notifications/quest_step_complete_notification_v2.tscn": ^"PanelContainer2/VBoxContainer/VBoxContainer/VBoxContainer/Title",
}

# 自動翻訳が無効な欄に、C# がその時の言語で訳した名前を一度だけ入れ、言語を切り替えても入れ直さない欄。
# 訳文を原文に戻してから自動翻訳を有効にし、切り替えた言語で表示されるようにする。
const TRANSLATED_NAME_LABELS := {
    "res://Entities/Thieving/thieving_recipe_type_container.tscn": {
        "label": ^"VBoxContainer/TypeName",
        # 英語POの ThievingRecipeType.DisplayName。
        "sources": ["NPCs", "Stalls", "Locked Chests", "Heists"],
    },
}

# プレイヤーが変えられる装備セット名の欄。初期の名前は英語でセーブに保存され、C# がそのまま入れる。
# ja.po で自動翻訳すると、ja.po の原文と同じ綴り（Mining など）の名前をプレイヤーが付けた時にも訳してしまう。
# 初期の名前だけを持つ翻訳ドメインを割り当て、ほかの名前は訳さない。
const LOADOUT_NAME_CONTROLS := {
    "res://Components/Loadouts/loadout_button.tscn": ^"MainPanel/HBoxContainer/SelectButton",
    "res://Entities/Combat/combat_active_view.tscn": ^"MarginContainer/VBoxContainer/MainContainer/LeftMargins/PanelContainer/HBoxContainer2/VBoxContainer/PanelContainer2/LoadoutsFoldableContainer/VBoxContainer/LoadoutsHeader/LoadoutsFoldableHeaderContainer/CurrentLoadoutLabel",
}
# 英語POの LoadoutSlot.DisplayName。
const DEFAULT_LOADOUT_NAMES: Array[String] = ["Loadout 1", "Loadout 2", "Loadout 3", "Loadout 4"]
const LOADOUT_NAME_DOMAIN := &"melvor2_japanese_loadout_names"


func _ready() -> void:
    _add_loadout_name_domain()
    super._ready()


func _on_node_added(node: Node) -> void:
    super._on_node_added(node)
    if LOADOUT_NAME_CONTROLS.has(node.scene_file_path):
        _translate_loadout_name(node.get_node_or_null(LOADOUT_NAME_CONTROLS[node.scene_file_path]) as Control)
    elif node.has_meta(LOADOUT_NAME_DOMAIN):
        # ドラッグ中の表示は欄の複製で、翻訳ドメインが引き継がれない。
        node.set_translation_domain(LOADOUT_NAME_DOMAIN)
    if TRANSLATED_NAME_LABELS.has(node.scene_file_path):
        # C# は AddChild の直後に名前を入れるため、入った後に処理する。
        _restore_source.call_deferred(node.get_instance_id())


func _name_label_for_scene(scene: String) -> NodePath:
    return LABELS.get(scene, ^"")


func _add_loadout_name_domain() -> void:
    var japanese := TranslationServer.get_translation_object("ja")
    if japanese == null:
        return
    var names := Translation.new()
    names.locale = "ja"
    for source in DEFAULT_LOADOUT_NAMES:
        var translated := japanese.get_message(source)
        if not translated.is_empty():
            names.add_message(source, translated)
    TranslationServer.get_or_add_domain(LOADOUT_NAME_DOMAIN).add_translation(names)


func _translate_loadout_name(control: Control) -> void:
    if control == null or control.auto_translate_mode != Node.AUTO_TRANSLATE_MODE_DISABLED:
        return
    control.set_meta(LOADOUT_NAME_DOMAIN, true)
    control.set_translation_domain(LOADOUT_NAME_DOMAIN)
    control.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_ALWAYS


func _restore_source(id: int) -> void:
    var scene := instance_from_id(id) as Control
    if scene == null or not scene.is_inside_tree():
        return
    var target: Dictionary = TRANSLATED_NAME_LABELS[scene.scene_file_path]
    var label := scene.get_node_or_null(target.label) as Label
    if label == null or label.auto_translate_mode != Node.AUTO_TRANSLATE_MODE_DISABLED:
        return
    for source: String in target.sources:
        if label.text == source or label.text == str(TranslationServer.translate(source)):
            label.text = source
            label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_ALWAYS
            return
