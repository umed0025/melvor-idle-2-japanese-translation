extends "LocalizedFormats.gd"

const ASTROLOGY_INFO := "HBoxContainer/ConstellationInfoContainer/PanelContainer/VBoxContainer/"
const FIREMAKING_BUTTON := "MainContainer/BottomContainer/ButtonContainer/PanelContainer/HBoxContainer/"
const HERBLORE_BOTTLING := "MarginContainer/PanelContainer/MarginContainer/CreatingRecipeContainer/VBoxContainer/ScrollContainer/VBoxContainer2/VBoxContainer/BottlingIntervalContainer/"
const SLAYER_TASK := "VBoxContainer/UnlockedContainer/VBoxContainer/MarginContainer/TaskInfoContainer/HBoxContainer/CurrentTaskContainer/"
const LABELS := {
    "res://Entities/Herblore/herblore_selected_recipe_container.tscn": ^"MarginContainer/PanelContainer/SelectedContainer/VBoxContainer2/ScrollContainer/VBoxContainer/VBoxContainer/HBoxContainer3/VBoxContainer/VBoxContainer/HBoxContainer/RecipeName",
}
const FORMATS := {
    "res://Components/ArtisanAction/sacrificial_anvil_description.tscn": {
        "MainContainer/BonusSaleValueInfo/BonusSaleValueLabel": "Gain {0:F1}x item sale value",
        "MainContainer/BonusXpInfo/BonuxXpLabel": "Gain {0:F1}x experience",
    },
    "res://Components/SlayerTasks/active_slayer_master_view.tscn": {
        SLAYER_TASK + "HBoxContainer2/HBoxContainer/CurrencyRewardQuantity": "[b]{0:N0}[/b] per kill",
    },
    "res://Components/Trackers/tracker_experience_view.tscn": {
        "PanelContainer/ExperienceContainer/TimeToLevelContainer/HBoxContainer/CurrentLevelLabel": "Level {0:n0}",
    },
    "res://Entities/Agility/agility_obstacle_view.tscn": {
        "VBoxContainer2/PanelContainer/VBoxContainer/VBoxContainer/DamageValue": "Damage on Fail: [b]1 - {0:N0}[/b]",
        "VBoxContainer2/PanelContainer/VBoxContainer/VBoxContainer/SuccessChance": "Success Chance: {0:P2}",
    },
    "res://Entities/Astrology/current_constellation_view.tscn": {
        ASTROLOGY_INFO + "HBoxContainer/KnowledgeNodesMainContainer/KnowledgeContainer/VBoxContainer/KnowledgePerStudy": "+{0:N2} per Study",
        ASTROLOGY_INFO + "HBoxContainer2/MinorNodesMainContainer/MinorNodesContainer/VBoxContainer/NextMinorNodeCost": "[color=#b5b5b5]Next unlock at[/color] [b]{0:N0} Knowledge[/b]",
    },
    "res://Entities/Bank/multi_item_info_panel.tscn": {
        "VBoxContainer/ItemStackCount": "{0:N0} Items Selected",
    },
    "res://Entities/Farming/farming_selected_recipe_view.tscn": {
        "SelectedContainer/VBoxContainer/RegrowContainer/VBoxContainer/HBoxContainer/HBoxContainer/RegrowLabel": "Regrows: [b]{0:N0}[/b]",
    },
    "res://Entities/Firemaking/firemaking_action_view.tscn": {
        FIREMAKING_BUTTON + "HBoxContainer2/LogIntervalLabel": "{0:0.00}s",
        FIREMAKING_BUTTON + "BonfireTimeContainer/BonfireTimeLabel": "+{0:0.##}s",
    },
    "res://Entities/Herblore/herblore_creating_recipe_container.tscn": {
        HERBLORE_BOTTLING + "VBoxContainer5/HBoxContainer/BottlesRemainingLabel": "{0:N0} Remaining",
    },
    "res://Entities/Hunting/hunting_animal_level_bonus_view.tscn": {
        "VBoxContainer/LevelLabel": "Level {0:N0}",
    },
    "res://Entities/Ranching/ranching_animal_variant_log_view.tscn": {
        "VBoxContainer/VariantCountLabel": "Seen {0:N0} times",
    },
    "res://Entities/Woodcutting/overgrowth_effect_icon.tscn": {
        "Tooltip/PanelContainer/VBoxContainer/StacksLeftLabel": "{0:N0} stack(s) left.",
    },
    "res://EventLog/event_log_view.tscn": {
        "VBoxContainer/MarginContainer/VBoxContainer/HBoxContainer/HiddenLabel": "{0:N0} hidden",
    },
    "res://InfoTables/grants_skill_xp_row.tscn": {
        "HBoxContainer/XpLabel": "[b][color=green]+{0:N0}[/color] Skill XP[/b]",
    },
}


func _formats_for_scene(scene: String) -> Dictionary:
    return FORMATS.get(scene, {})


func _name_label_for_scene(scene: String) -> NodePath:
    return LABELS.get(scene, ^"")
