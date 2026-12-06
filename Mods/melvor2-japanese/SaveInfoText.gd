extends "LocalizedFormats.gd"

const SAVE_INFO_SCENE := "res://MainMenu/save_info_view.tscn"
const FORMATS := {
    "Center/InfoContainer/TotalLevel": "Total Level {0:N0}",
}


func _formats_for_scene(scene: String) -> Dictionary:
    return FORMATS if scene == SAVE_INFO_SCENE else {}
