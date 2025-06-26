extends Control

@onready var title_label = $VBoxContainer/Title
@onready var new_game_button = $VBoxContainer/NewGameButton
@onready var settings_button = $VBoxContainer/SettingsButton
@onready var quit_button = $VBoxContainer/QuitButton
@onready var settings_panel = $SettingsPanel
@onready var settings_title = $SettingsPanel/VBoxContainer/Title
@onready var language_label = $SettingsPanel/VBoxContainer/LanguageContainer/Label
@onready var language_option = $SettingsPanel/VBoxContainer/LanguageContainer/LanguageOptionButton
@onready var players_label = $SettingsPanel/VBoxContainer/PlayerCountContainer/Label
@onready var player_count_spin = $SettingsPanel/VBoxContainer/PlayerCountContainer/PlayerCountSpinBox
@onready var difficulty_label = $SettingsPanel/VBoxContainer/DifficultyContainer/Label
@onready var difficulty_option = $SettingsPanel/VBoxContainer/DifficultyContainer/DifficultyOptionButton
@onready var close_settings_button = $SettingsPanel/VBoxContainer/CloseButton

func _init() -> void:
	add_to_group("translated_ui")

func _ready() -> void:
	setup_buttons()
	setup_settings()
	update_translations()

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		update_translations()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):  # ESC key
		if settings_panel.visible:
			settings_panel.hide()
		else:
			_on_quit_pressed()

func setup_buttons() -> void:
	new_game_button.pressed.connect(_on_new_game_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	close_settings_button.pressed.connect(_on_close_settings_pressed)

func setup_settings() -> void:
	# Setup language options
	language_option.clear()
	var languages = LocalizationManager.get_supported_languages()
	var index = 0
	for code in languages:
		language_option.add_item(languages[code], index)
		language_option.set_item_metadata(index, code)
		if code == LocalizationManager.get_current_language():
			language_option.selected = index
		index += 1
	
	language_option.item_selected.connect(_on_language_selected)

	# Setup difficulty options
	difficulty_option.clear()
	difficulty_option.add_item(tr("EASY"), 0)
	difficulty_option.add_item(tr("HARD"), 1)
	difficulty_option.selected = GameManager.ai_difficulty - 1
	difficulty_option.item_selected.connect(_on_difficulty_selected)

	# Setup player count spin box
	player_count_spin.value = GameManager.player_count
	player_count_spin.value_changed.connect(_on_player_count_changed)

func _on_new_game_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/game.tscn")

func _on_settings_pressed() -> void:
	settings_panel.show()

func _on_close_settings_pressed() -> void:
	settings_panel.hide()

func _on_quit_pressed() -> void:
	get_tree().quit()

func _on_language_selected(index: int) -> void:
	var language_code = language_option.get_item_metadata(index)
	LocalizationManager.set_language(language_code)

func _on_difficulty_selected(index: int) -> void:
	GameManager.ai_difficulty = index + 1

func _on_player_count_changed(value: float) -> void:
	GameManager.player_count = int(value)

func update_translations() -> void:
	if not is_node_ready():
		return
		
	title_label.text = tr("TITLE")
	new_game_button.text = tr("NEW_GAME")
	settings_button.text = tr("SETTINGS")
	quit_button.text = tr("QUIT")
	
	settings_title.text = tr("SETTINGS")
	language_label.text = tr("LANGUAGE")
	difficulty_label.text = tr("DIFFICULTY")
	players_label.text = tr("PLAYERS")
	close_settings_button.text = tr("CLOSE")
	
	# Update difficulty options
	if difficulty_option.item_count >= 2:
		difficulty_option.set_item_text(0, tr("EASY"))
		difficulty_option.set_item_text(1, tr("HARD")) 
