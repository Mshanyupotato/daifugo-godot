extends Node

signal language_changed(new_language: String)

const SUPPORTED_LANGUAGES = {
	"en": "English",
	"fr": "Français",
	"ru": "Русский",
	"zh_CN": "简体中文"
}

var current_language: String = "en"

func _ready() -> void:
	# Load saved language or use system language if available
	var saved_lang = get_saved_language()
	if saved_lang in SUPPORTED_LANGUAGES:
		current_language = saved_lang
	elif TranslationServer.get_locale().substr(0, 2) in SUPPORTED_LANGUAGES:
		current_language = TranslationServer.get_locale().substr(0, 2)
	
	_apply_language(current_language)

func get_supported_languages() -> Dictionary:
	return SUPPORTED_LANGUAGES

func get_current_language() -> String:
	return current_language

func set_language(language_code: String) -> void:
	if language_code in SUPPORTED_LANGUAGES:
		current_language = language_code
		_apply_language(language_code)
		save_language(language_code)
		emit_signal("language_changed", language_code)

func _apply_language(lang_code: String) -> void:
	TranslationServer.set_locale(lang_code)
	
	# Force update all nodes to refresh translations
	get_tree().call_group("translated_ui", "update_translations")
	
	# Force scene tree to update translations
	get_tree().root.propagate_notification(NOTIFICATION_TRANSLATION_CHANGED)

func save_language(lang_code: String) -> void:
	var config = ConfigFile.new()
	config.set_value("language", "current", lang_code)
	var err = config.save("user://settings.cfg")
	if err != OK:
		print("Failed to save language setting: ", err)

func get_saved_language() -> String:
	var config = ConfigFile.new()
	var err = config.load("user://settings.cfg")
	if err == OK:
		return config.get_value("language", "current", "en")
	return "en" 
