extends Control

signal clicked

@export var suit: GameManager.CardSuit = GameManager.CardSuit.HEARTS
@export var rank: int = 3
@export var face_up: bool = true
@export var selected: bool = false:
	set(value):
		selected = value
		$SelectionHighlight.visible = value

@onready var card_face = $CardFace
@onready var card_back = $CardBack
@onready var top_rank = $CardFace/TopRank
@onready var bottom_rank = $CardFace/BottomRank
@onready var suit_label = $CardFace/Suit
@onready var selection_highlight = $SelectionHighlight

func _ready() -> void:
	update_display()
	gui_input.connect(_on_gui_input)
	
	# Set initial visibility
	card_face.visible = face_up
	card_back.visible = not face_up
	selection_highlight.visible = selected

func update_display() -> void:
	card_face.visible = face_up
	card_back.visible = not face_up
	
	if face_up:
		var rank_text = GameManager.RANKS[rank]
		top_rank.text = rank_text
		bottom_rank.text = rank_text
		
		match suit:
			GameManager.CardSuit.HEARTS: 
				suit_label.text = "♥"
				suit_label.add_theme_color_override("font_color", Color.RED)
				top_rank.add_theme_color_override("font_color", Color.RED)
				bottom_rank.add_theme_color_override("font_color", Color.RED)
			GameManager.CardSuit.DIAMONDS:
				suit_label.text = "♦"
				suit_label.add_theme_color_override("font_color", Color.RED)
				top_rank.add_theme_color_override("font_color", Color.RED)
				bottom_rank.add_theme_color_override("font_color", Color.RED)
			GameManager.CardSuit.CLUBS:
				suit_label.text = "♣"
				suit_label.add_theme_color_override("font_color", Color.BLACK)
				top_rank.add_theme_color_override("font_color", Color.BLACK)
				bottom_rank.add_theme_color_override("font_color", Color.BLACK)
			GameManager.CardSuit.SPADES:
				suit_label.text = "♠"
				suit_label.add_theme_color_override("font_color", Color.BLACK)
				top_rank.add_theme_color_override("font_color", Color.BLACK)
				bottom_rank.add_theme_color_override("font_color", Color.BLACK)
			GameManager.CardSuit.JOKER:
				suit_label.text = "★"
				suit_label.add_theme_color_override("font_color", Color.PURPLE)
				top_rank.add_theme_color_override("font_color", Color.PURPLE)
				bottom_rank.add_theme_color_override("font_color", Color.PURPLE)

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		emit_signal("clicked")

func get_value() -> int:
	return rank

func get_suit_symbol() -> String:
	match suit:
		GameManager.CardSuit.HEARTS: return "♥"
		GameManager.CardSuit.DIAMONDS: return "♦"
		GameManager.CardSuit.CLUBS: return "♣"
		GameManager.CardSuit.SPADES: return "♠"
		GameManager.CardSuit.JOKER: return "★"
		_: return "?"

func get_suit_string() -> String:
	match suit:
		GameManager.CardSuit.HEARTS: return "HEARTS"
		GameManager.CardSuit.DIAMONDS: return "DIAMONDS"
		GameManager.CardSuit.CLUBS: return "CLUBS"
		GameManager.CardSuit.SPADES: return "SPADES"
		GameManager.CardSuit.JOKER: return "JOKER"
		_: return "UNKNOWN"

func _to_string() -> String:
	var rank_str = GameManager.RANKS[rank]
	return rank_str + get_suit_symbol() 
