extends Node

signal cards_changed
signal cards_selected(cards: Array)

var player_id: int = 0
var player_name: String = "Player"
var role: int = GameManager.PlayerRole.HINMIN
var hand: Array = []
var selected_cards: Array = []

func add_card(card: Node) -> void:
    hand.append(card)
    card.card_selected.connect(_on_card_selected)
    card.card_deselected.connect(_on_card_deselected)
    emit_signal("cards_changed")

func remove_cards(cards: Array) -> void:
    for card in cards:
        hand.erase(card)
        card.queue_free()
    emit_signal("cards_changed")

func _on_card_selected(card: Node) -> void:
    selected_cards.append(card)
    emit_signal("cards_selected", selected_cards)

func _on_card_deselected(card: Node) -> void:
    selected_cards.erase(card)
    emit_signal("cards_selected", selected_cards)

func clear_selection() -> void:
    for card in selected_cards:
        if is_instance_valid(card):
            card.is_selected = false
            card.selection_highlight.visible = false
    selected_cards.clear()
    emit_signal("cards_selected", selected_cards)

func can_play() -> bool:
    if selected_cards.is_empty():
        return false
    return GameManager.is_valid_play(selected_cards)

func play_selected_cards() -> bool:
    if not can_play():
        return false
    
    var cards_to_play = selected_cards.duplicate()
    GameManager.play_cards(player_id, cards_to_play)
    clear_selection()
    return true

func pass_turn() -> void:
    clear_selection()
    GameManager.next_turn()

func start_turn() -> void:
    # This function is not provided in the original file or the new code block
    # It's assumed to exist as it's called in the pass_turn function
    pass

func get_valid_plays() -> Array:
    var valid_plays = []
    # This will be implemented to return all valid card combinations
    # from the current hand based on the game state
    return valid_plays

func set_role(new_role: int) -> void:
    role = new_role
    # Additional role-specific setup can be added here

func _on_card_clicked(card: Node2D) -> void:
    if card in selected_cards:
        selected_cards.erase(card)
    else:
        selected_cards.append(card)
    card.toggle_selected() 