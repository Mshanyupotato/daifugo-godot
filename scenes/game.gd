extends Control

@onready var back_button = $UI/TopBar/BackButton
@onready var turn_label = $UI/TopBar/GameInfo/TurnLabel
@onready var status_label = $UI/TopBar/GameInfo/StatusLabel
@onready var pass_button = $UI/BottomBar/PassButton
@onready var play_button = $UI/BottomBar/PlayButton
@onready var last_played_cards = $GameTable/PlayArea/LastPlayedCards
@onready var game_end_panel = $UI/GameEndPanel
@onready var rankings_container = $UI/GameEndPanel/VBoxContainer/Rankings
@onready var continue_button = $UI/GameEndPanel/VBoxContainer/ContinueButton
@onready var game_end_title = $UI/GameEndPanel/VBoxContainer/Title

var player_hands = {}
var selected_cards = []
var card_scene = preload("res://scenes/card.tscn")

func _ready() -> void:
	setup_ui()
	setup_game()
	add_to_group("translated_ui")
	update_translations()

func setup_ui() -> void:
	back_button.pressed.connect(_on_back_pressed)
	pass_button.pressed.connect(_on_pass_pressed)
	play_button.pressed.connect(_on_play_pressed)
	continue_button.pressed.connect(_on_continue_pressed)
	
	# Create card displays for each player position
	for i in range(GameManager.player_count):
		var player_node = $GameTable/PlayerPositions.get_child(i)
		if i == 0:  # Human player
			player_hands[i] = player_node.get_node("Cards")
		else:  # AI players
			if i == 2:  # Top player (AI2)
				player_hands[i] = player_node.get_node("Cards")
			else:  # Side players (AI1 and AI3)
				player_hands[i] = {
					"top": player_node.get_node("CardRows/TopRow"),
					"bottom": player_node.get_node("CardRows/BottomRow")
				}

func setup_game() -> void:
	# Connect to GameManager signals
	GameManager.game_state_changed.connect(_on_game_state_changed)
	GameManager.current_player_changed.connect(_on_current_player_changed)
	GameManager.cards_played.connect(_on_cards_played)
	GameManager.player_passed.connect(_on_player_passed)
	GameManager.round_ended.connect(_on_round_ended)
	GameManager.game_ended.connect(_on_game_ended)
	GameManager.table_cleared.connect(_on_table_cleared)
	
	# Start new game
	GameManager.start_new_game()

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _on_pass_pressed() -> void:
	if GameManager.current_player_index == 0:
		GameManager.pass_turn(0)
		clear_selection()

func _on_play_pressed() -> void:
	if GameManager.current_player_index == 0 and not selected_cards.is_empty():
		if GameManager.play_cards(0, selected_cards):
			clear_selection()

func _on_continue_pressed() -> void:
	game_end_panel.hide()
	if GameManager.current_state == GameManager.GameState.GAME_END:
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _on_game_state_changed(new_state: GameManager.GameState) -> void:
	match new_state:
		GameManager.GameState.PLAYING:
			update_ui()
		GameManager.GameState.ROUND_END:
			pass_button.disabled = true
			play_button.disabled = true
		GameManager.GameState.GAME_END:
			show_game_end()

func _on_current_player_changed(player_id: int) -> void:
	# First update UI for new turn
	update_ui()
	
	# Always show a clear message when it becomes player's turn
	if player_id == 0:
		var message = tr("YOUR_TURN")
		if GameManager.last_played_cards.is_empty():
			message += "\n" + tr("PLAY_ANY")
		else:
			var count = str(GameManager.last_played_cards.size())
			var word = tr("CARD_SINGLE") if GameManager.last_played_cards.size() == 1 else tr("CARD_MULTIPLE")
			message += "\n" + tr("MUST_MATCH_COUNT").format({
				"count": count,
				"cards": word
			})
		update_status(message)
	
	# If it's an AI's turn, let them play after a short delay
	if player_id != 0 and GameManager.players[player_id].is_ai:
		get_tree().create_timer(1.0).timeout.connect(func():
			if GameManager.current_player_index == player_id:  # Make sure it's still AI's turn
				ai_take_turn(player_id)
		)

func _on_cards_played(player_id: int, cards: Array) -> void:
	# Update last played cards display
	clear_last_played_cards()
	for card in cards:
		var card_display = card_scene.instantiate()
		card_display.suit = card.suit
		card_display.rank = card.rank
		last_played_cards.add_child(card_display)
	
	update_hand_display(player_id)
	
	# Build the message with correct card count and translation
	var card_count = str(cards.size())
	var card_word = tr("CARD_SINGLE") if cards.size() == 1 else tr("CARD_MULTIPLE")
	var message = tr("PLAYER") + " " + str(player_id + 1) + " " + tr("PLAYED_CARDS").format({"count": card_count, "cards": card_word})
	
	# Add special effect messages
	if cards[0].rank == 8:
		message += "\n" + tr("SKIP_EFFECT")
	elif cards.size() == 4 and cards[0].rank != 8:
		message += "\n" + tr("REVOLUTION")
	
	update_status(message)
	
	# If it's player's turn after this play, show the turn message after a short delay
	if GameManager.current_player_index == 0:
		get_tree().create_timer(0.5).timeout.connect(func():
			if GameManager.current_player_index == 0:  # Double check it's still player's turn
				var turn_msg = tr("YOUR_TURN")
				if GameManager.last_played_cards.is_empty():
					turn_msg += "\n" + tr("PLAY_ANY")
				else:
					var num_cards = str(GameManager.last_played_cards.size())
					var card_type = tr("CARD_SINGLE") if GameManager.last_played_cards.size() == 1 else tr("CARD_MULTIPLE")
					turn_msg += "\n" + tr("MUST_MATCH_COUNT").format({
						"count": num_cards,
						"cards": card_type
					})
				update_status(turn_msg)
		)

func _on_player_passed(player_id: int) -> void:
	var message = tr("PLAYER") + " " + str(player_id + 1) + " " + tr("PASSED")
	if GameManager.consecutive_passes >= GameManager.players.size() - 1:
		message += "\n" + tr("NEW_TURN_STARTED")
	update_status(message)

func _on_round_ended(rankings: Array) -> void:
	show_round_end(rankings)

func _on_game_ended(final_rankings: Array) -> void:
	show_game_end()

func _on_table_cleared() -> void:
	clear_last_played_cards()
	# If it's player's turn after table clear, show appropriate message
	if GameManager.current_player_index == 0:
		update_status(tr("YOUR_TURN") + "\n" + tr("PLAY_ANY"))
	else:
		update_status(tr("NEW_TURN_STARTED"))

func update_ui() -> void:
	var current_player = GameManager.current_player_index
	var turn_info = GameManager.get_turn_info()
	
	# Update turn indicator
	if turn_label:
		turn_label.text = tr("TURN") + " " + str(turn_info.turn_count)
	
	if current_player == 0:
		if pass_button:
			pass_button.disabled = false
		if play_button:
			play_button.disabled = selected_cards.is_empty() or not GameManager.is_valid_play(selected_cards)
	else:
		if status_label:
			status_label.text = tr("WAITING_FOR_TURN") + "\n" + tr("PLAYER") + " " + str(current_player + 1) + " " + tr("TURN")
		if pass_button:
			pass_button.disabled = true
		if play_button:
			play_button.disabled = true
	
	# Update all hand displays
	for player_id in player_hands.keys():
		update_hand_display(player_id)

func update_hand_display(player_id: int) -> void:
	var player = GameManager.players[player_id]
	
	# Sort cards from lowest to highest
	var sorted_hand = player.hand.duplicate()
	sorted_hand.sort_custom(func(a, b): return a.get_value() < b.get_value())
	
	if player_id == 0 or player_id == 2:  # Human player or top AI - single row
		var hand_container = player_hands[player_id]
		# Clear existing cards
		for child in hand_container.get_children():
			child.queue_free()
		
		# Add all cards in a single row
		for card in sorted_hand:
			var card_display = card_scene.instantiate()
			card_display.suit = card.suit
			card_display.rank = card.rank
			if player_id == 0:  # Only add click handlers for human player
				card_display.clicked.connect(_on_card_clicked.bind(card_display, card))
			else:  # Hide card faces for AI
				card_display.face_up = false
			hand_container.add_child(card_display)
	else:  # Side AI players - two rows
		var hand_rows = player_hands[player_id]
		
		# Clear existing cards
		for row in hand_rows.values():
			for child in row.get_children():
				child.queue_free()
		
		# Add new cards in two rows
		var cards_per_row = ceil(sorted_hand.size() / 2.0)
		
		for i in range(sorted_hand.size()):
			var card = sorted_hand[i]
			var card_display = card_scene.instantiate()
			card_display.suit = card.suit
			card_display.rank = card.rank
			card_display.face_up = false  # Hide card faces for AI players
			
			# Add to appropriate row
			if i < cards_per_row:
				hand_rows["top"].add_child(card_display)
			else:
				hand_rows["bottom"].add_child(card_display)

func update_status(text: String) -> void:
	if status_label:
		status_label.text = text

func clear_last_played_cards() -> void:
	for child in last_played_cards.get_children():
		child.queue_free()

func clear_selection() -> void:
	selected_cards.clear()
	
	# Clear visual selection
	if 0 in player_hands:
		var hand_container = player_hands[0]
		for card_display in hand_container.get_children():
			card_display.selected = false
	
	play_button.disabled = true

func _on_card_clicked(card_display: Control, card: GameManager.Card) -> void:
	if GameManager.current_player_index != 0:
		return
		
	if card in selected_cards:
		selected_cards.erase(card)
		card_display.selected = false
	else:
		selected_cards.append(card)
		card_display.selected = true
	
	play_button.disabled = selected_cards.is_empty() or not GameManager.is_valid_play(selected_cards)

func ai_take_turn(ai_id: int) -> void:
	var ai_player = GameManager.players[ai_id]
	var valid_plays = get_valid_plays(ai_player.hand)
	
	if valid_plays.is_empty():
		GameManager.pass_turn(ai_id)
		return
	
	# Choose play based on difficulty
	var chosen_play
	if ai_player.difficulty == 1:  # Easy
		valid_plays.shuffle()
		chosen_play = valid_plays[0]
	else:  # Hard
		chosen_play = get_strategic_play(valid_plays, ai_player.hand)
	
	GameManager.play_cards(ai_id, chosen_play)

func get_valid_plays(hand: Array) -> Array:
	var plays = []
	
	# Single cards
	for card in hand:
		if GameManager.is_valid_play([card]):
			plays.append([card])
	
	# Pairs
	for i in range(hand.size() - 1):
		for j in range(i + 1, hand.size()):
			if hand[i].rank == hand[j].rank:
				var pair = [hand[i], hand[j]]
				if GameManager.is_valid_play(pair):
					plays.append(pair)
	
	# Three of a kind
	for i in range(hand.size() - 2):
		for j in range(i + 1, hand.size() - 1):
			for k in range(j + 1, hand.size()):
				if hand[i].rank == hand[j].rank and hand[j].rank == hand[k].rank:
					var three = [hand[i], hand[j], hand[k]]
					if GameManager.is_valid_play(three):
						plays.append(three)
	
	# Four of a kind
	for i in range(hand.size() - 3):
		for j in range(i + 1, hand.size() - 2):
			for k in range(j + 1, hand.size() - 1):
				for l in range(k + 1, hand.size()):
					if hand[i].rank == hand[j].rank and hand[j].rank == hand[k].rank and hand[k].rank == hand[l].rank:
						var four = [hand[i], hand[j], hand[k], hand[l]]
						if GameManager.is_valid_play(four):
							plays.append(four)
	
	return plays

func get_strategic_play(valid_plays: Array, hand: Array) -> Array:
	# Sort plays by priority
	valid_plays.sort_custom(func(a, b):
		# Prefer playing multiple cards if possible
		if a.size() != b.size():
			return a.size() > b.size()
		
		# If same size, prefer lower cards unless we can win
		var a_can_win = hand.size() - a.size() == 0
		var b_can_win = hand.size() - b.size() == 0
		
		if a_can_win != b_can_win:
			return a_can_win
		
		# If neither can win, play lower cards first
		return a[0].rank < b[0].rank
	)
	
	return valid_plays[0]

func show_round_end(rankings: Array) -> void:
	# Clear previous rankings
	for child in rankings_container.get_children():
		rankings_container.remove_child(child)
		child.queue_free()
	

	# Show new rankings with scores
	for i in range(rankings.size()):
		var player = rankings[i]
		var role_name = GameManager.PlayerRole.keys()[player.role]
		var label = Label.new()
		label.text = str(i + 1) + ". " + tr("PLAYER") + " " + str(player.id + 1) + \
					" - " + tr(role_name) + " (" + tr("SCORE") + ": " + str(player.round_score) + ")"
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rankings_container.add_child(label)
	
	if game_end_title:
		game_end_title.text = tr("ROUND_END")
	game_end_panel.show()

func show_game_end() -> void:
	# Clear previous rankings
	for child in rankings_container.get_children():
		rankings_container.remove_child(child)
		child.queue_free()
	
	if game_end_title:
		game_end_title.text = tr("GAME_END")
	
	# Show final rankings with total scores
	var sorted_players = GameManager.players.duplicate()
	sorted_players.sort_custom(func(a, b): return a.total_score > b.total_score)
	
	for i in range(sorted_players.size()):
		var player = sorted_players[i]
		var label = Label.new()
		label.text = str(i + 1) + ". " + tr("PLAYER") + " " + str(player.id + 1) + \
					" (" + tr("TOTAL_SCORE") + ": " + str(player.total_score) + ")"
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rankings_container.add_child(label)
	
	if continue_button:
		continue_button.text = tr("BACK_TO_MENU")
	
	if game_end_panel:
		game_end_panel.show()

func update_translations() -> void:
	if not is_node_ready():
		return
	
	if back_button:
		back_button.text = tr("BACK")
	if pass_button:
		pass_button.text = tr("PASS")
	if play_button:
		play_button.text = tr("PLAY")
	if continue_button:
		continue_button.text = tr("CONTINUE")
	
	# Update current UI state
	update_ui()
	
	# Update game end panel if visible
	if game_end_panel and game_end_panel.visible:
		if game_end_title:
			if GameManager.current_state == GameManager.GameState.ROUND_END:
				game_end_title.text = tr("ROUND_END")
			else:
				game_end_title.text = tr("GAME_END")
		if continue_button:
			continue_button.text = tr("BACK_TO_MENU")
