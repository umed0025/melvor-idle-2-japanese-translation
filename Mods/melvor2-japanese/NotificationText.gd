extends "LocalizedFormats.gd"

const DIR := "res://Notifications/"
const QUEST_TITLE := ^"PanelContainer2/VBoxContainer/VBoxContainer/VBoxContainer/Title"
const LABELS := {
    DIR + "quest_step_progress_notification_v2.tscn": QUEST_TITLE,
    DIR + "quest_step_complete_notification_v2.tscn": QUEST_TITLE,
}
const FORMATS := {
    DIR + "item_notification.tscn": {
        "MainContainer/HBoxContainer/VBoxContainer/InBankQty": "{0:N0} in Bank",
    },
    DIR + "currency_notification.tscn": {
        "MainContainer2/HBoxContainer/VBoxContainer/InBankQty": "{0:N0} in Wallet",
    },
}


func _formats_for_scene(scene: String) -> Dictionary:
    return FORMATS.get(scene, {})


func _name_label_for_scene(scene: String) -> NodePath:
    return LABELS.get(scene, ^"")
