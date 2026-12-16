extends "LocalizedFormats.gd"

const DIR := "res://Entities/Thieving/"
const DETAILS := "MarginContainer/PanelContainer/UnlockedContainer/HBoxContainer/VBoxContainer/"
const DROP_CHANCES := "MarginContainer/MarginContainer/PanelContainer/MarginContainer/MainContainer/VBoxContainer2/"
const LABELS := {
    DIR + "thieving_location_select_view.tscn": ^"UnlockedContainer/VBoxContainer/HeaderContainer/DisplayName",
}
const FORMATS := {
    DIR + "thieving_recipe_view.tscn": {
        DETAILS + "MarginContainer/HBoxContainer/MaxHit": "Max Hit: [b]1 - {0:N0}[/b]",
        DETAILS + "MarginContainer/HBoxContainer/Perception": "Perception: [b]{0:N0}[/b]",
        DETAILS + "HBoxContainer2/VBoxContainer/Fortune": "Fortune: [b]{0:N0}[/b]",
        DETAILS + "HBoxContainer2/VBoxContainer/Stealth": "Stealth: [b]{0:N0}[/b]",
        DETAILS + "HBoxContainer2/VBoxContainer/SuccessChance": "Success Chance: [b]{0:P2}[/b]",
    },
    DIR + "view_thieving_drops_modal.tscn": {
        DROP_CHANCES + "CurrencyContainer/CurrencyChanceDoubleLabel": "Currency ({0:P2})",
        DROP_CHANCES + "CommonContainer/CommonDoubleLabel": "Common ({0:P2})",
        DROP_CHANCES + "RareContainer/RareDoubleLabel": "Rare ({0:P2})",
    },
}


func _formats_for_scene(scene: String) -> Dictionary:
    return FORMATS.get(scene, {})


func _name_label_for_scene(scene: String) -> NodePath:
    return LABELS.get(scene, ^"")
