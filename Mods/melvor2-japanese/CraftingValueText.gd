extends "LocalizedFormats.gd"

const VALUE_PATH := "MarginContainer/PanelContainer/CreatingRecipeContainer/VBoxContainer/VBoxContainer2/HBoxContainer/HBoxContainer/ValueLabel"
const HERBLORE_VALUE_PATH := "MarginContainer/PanelContainer/MarginContainer/CreatingRecipeContainer/VBoxContainer/ScrollContainer/VBoxContainer2/HBoxContainer/HBoxContainer/ValueLabel"
const SOURCE := "Value: {0:N0}"
const FORMATS := {
    "res://Entities/Cooking/cooking_creating_recipe_container.tscn": {VALUE_PATH: SOURCE},
    "res://Components/ArtisanAction/artisan_creating_recipe_container.tscn": {VALUE_PATH: SOURCE},
    "res://Entities/Herblore/herblore_creating_recipe_container.tscn": {HERBLORE_VALUE_PATH: SOURCE},
}


func _formats_for_scene(scene: String) -> Dictionary:
    return FORMATS.get(scene, {})
