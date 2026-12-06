extends "LocalizedFormats.gd"

const DIFFICULTY_SCENE := "res://Entities/Cooking/cooking_difficulty_view.tscn"
const STATS := "MarginContainer/PanelContainer/MarginContainer/HBoxContainer/"
const FORMATS := {
    STATS + "ProficiencyLabel": "[color=#E9DFC1]Your [color=#FFD16D]Proficiency[/color]: {0:N0}[/color]",
    STATS + "DifficultyLabel": "[color=#E9DFC1]Product [color=#FFD16D]Difficulty[/color]: {0:N0}[/color]",
    STATS + "SuccessChanceLabel": "[color=#E9DFC1]Success Chance: {0:p2}[/color]",
}

func _formats_for_scene(scene: String) -> Dictionary:
    return FORMATS if scene == DIFFICULTY_SCENE else {}
