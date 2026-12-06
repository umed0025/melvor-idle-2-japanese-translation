extends "LocalizedFormats.gd"

const DIR := "res://Notifications/"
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
