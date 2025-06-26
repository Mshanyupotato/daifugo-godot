extends Node

signal game_state_changed(new_state: GameState)
signal current_player_changed(player_id: int)
signal cards_played(player_id: int, cards: Array)
signal player_passed(player_id: int)
signal round_ended(rankings: Array)
signal game_ended(final_rankings: Array)
signal cards_exchanged()
signal table_cleared()

enum GameState { SETUP, DEALING, CARD_EXCHANGE, PLAYING, ROUND_END, GAME_END }
enum CardSuit { HEARTS, DIAMONDS, CLUBS, SPADES, JOKER }
enum PlayerRole { DAIFUGO, FUGO, HINMIN, DAIHINMIN }

const RANKS = {
	1: "JOKER", 3: "3", 4: "4", 5: "5", 6: "6", 7: "7", 8: "8", 9: "9", 10: "10",
	11: "J", 12: "Q", 13: "K", 14: "A", 15: "2"
}

const CARDS_TO_EXCHANGE = {
	PlayerRole.DAIFUGO: 2,  # Gives 2 worst cards
	PlayerRole.FUGO: 1,     # Gives 1 worst card
	PlayerRole.HINMIN: 1,   # Gets 1 best card
	PlayerRole.DAIHINMIN: 2 # Gets 2 best cards
}

var current_state: GameState = GameState.SETUP
var current_player_index: int = 0
var last_played_by: int = -1
var players: Array[Player] = []
var last_played_cards: Array = []
var consecutive_passes: int = 0
var is_revolution: bool = false
var round_number: int = 1
var turn_count: int = 1

# Game settings
var player_count: int = 4
var ai_difficulty: int = 1

class Card:
	var suit: CardSuit
	var rank: int
	
	func _init(s: CardSuit, r: int):
		suit = s
		rank = r
	
	func get_value() -> int:
		if suit == CardSuit.JOKER:
			return 20  # Joker is highest
		elif rank == 2:  # 2 is always second highest
			return 19
		elif rank == 3:  # 3 is always lowest
			return 1
		return rank
	
	func get_display_rank() -> String:
		return RANKS[rank]
	
	func get_suit_symbol() -> String:
		match suit:
			CardSuit.HEARTS: return "♥"
			CardSuit.DIAMONDS: return "♦"
			CardSuit.CLUBS: return "♣"
			CardSuit.SPADES: return "♠"
			CardSuit.JOKER: return "★"
			_: return "?"
	
	func get_color() -> Color:
		if suit == CardSuit.JOKER:
			return Color.PURPLE
		return Color.RED if suit in [CardSuit.HEARTS, CardSuit.DIAMONDS] else Color.BLACK

class Player:
	var id: int
	var name: String
	var hand: Array = []
	var role: PlayerRole = PlayerRole.HINMIN
	var is_ai: bool = false
	var difficulty: int = 1
	var round_score: int = 0
	var total_score: int = 0
	
	func _init(p_id: int, p_name: String, ai: bool = false, diff: int = 1):
		id = p_id
		name = p_name
		is_ai = ai
		difficulty = diff
	
	func reset_round_score() -> void:
		round_score = 0
	
	func add_round_score(score: int) -> void:
		round_score = score
		total_score += score

# Score values for each role
const ROLE_SCORES = {
	PlayerRole.DAIFUGO: 5,
	PlayerRole.FUGO: 3,
	PlayerRole.HINMIN: 1,
	PlayerRole.DAIHINMIN: 0
}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func start_new_game() -> void:
	current_state = GameState.SETUP
	round_number = 1
	turn_count = 1
	is_revolution = false
	consecutive_passes = 0
	last_played_cards.clear()
	last_played_by = -1
	_setup_players()
	_deal_cards()
	
	if round_number > 1:
		current_state = GameState.CARD_EXCHANGE
		_handle_card_exchange()
	else:
		current_state = GameState.PLAYING
		_find_starting_player()
	
	emit_signal("game_state_changed", current_state)
	emit_signal("current_player_changed", current_player_index)
	emit_signal("table_cleared")  # Clear table at start of game

func _setup_players() -> void:
	players.clear()
	players.append(Player.new(0, "Player"))
	for i in range(1, player_count):
		players.append(Player.new(i, "AI " + str(i), true, ai_difficulty))

func _deal_cards() -> void:
	var deck: Array = []
	
	# Create standard 52-card deck plus 2 Jokers
	for suit in range(CardSuit.HEARTS, CardSuit.JOKER):
		for rank in range(3, 16):  # 3 to 2 (15)
			deck.append(Card.new(suit, rank))
	
	# Add 2 Jokers
	deck.append(Card.new(CardSuit.JOKER, 1))
	deck.append(Card.new(CardSuit.JOKER, 1))
	
	# Shuffle deck
	deck.shuffle()
	
	# Calculate cards per player to ensure even distribution
	var cards_per_player = deck.size() / players.size()
	# Remove excess cards if necessary
	while deck.size() > cards_per_player * players.size():
		deck.pop_back()
	
	# Deal cards
	for i in range(players.size()):
		players[i].hand.clear()
		for j in range(cards_per_player):
			players[i].hand.append(deck.pop_front())
		_sort_hand(players[i].hand)

func _sort_hand(hand: Array) -> void:
	hand.sort_custom(func(a, b): return a.get_value() > b.get_value())

func _handle_card_exchange() -> void:
	# For each Daifugo and Fugo, exchange cards with Daihinmin and Hinmin
	for from_player in players:
		if from_player.role in [PlayerRole.DAIFUGO, PlayerRole.FUGO]:
			var to_player = _find_player_by_role(
				PlayerRole.DAIHINMIN if from_player.role == PlayerRole.DAIFUGO else PlayerRole.HINMIN
			)
			if to_player:
				var num_cards = CARDS_TO_EXCHANGE[from_player.role]
				var worst_cards = _get_worst_cards(from_player.hand, num_cards)
				var best_cards = _get_best_cards(to_player.hand, num_cards)
				
				# Exchange cards
				for i in range(num_cards):
					from_player.hand.erase(worst_cards[i])
					to_player.hand.erase(best_cards[i])
					from_player.hand.append(best_cards[i])
					to_player.hand.append(worst_cards[i])
				
				# Resort hands
				_sort_hand(from_player.hand)
				_sort_hand(to_player.hand)
	
	emit_signal("cards_exchanged")
	current_state = GameState.PLAYING
	_find_starting_player()
	emit_signal("game_state_changed", current_state)

func _find_player_by_role(role: PlayerRole) -> Player:
	for player in players:
		if player.role == role:
			return player
	return null

func _get_worst_cards(hand: Array, count: int) -> Array:
	var sorted_hand = hand.duplicate()
	_sort_hand(sorted_hand)
	return sorted_hand.slice(sorted_hand.size() - count)

func _get_best_cards(hand: Array, count: int) -> Array:
	var sorted_hand = hand.duplicate()
	_sort_hand(sorted_hand)
	return sorted_hand.slice(0, count)

func _find_starting_player() -> void:
	# In first round, player with 3 of diamonds starts
	if round_number == 1:
		for i in range(players.size()):
			for card in players[i].hand:
				if card.suit == CardSuit.DIAMONDS and card.rank == 3:
					current_player_index = i
					break
	else:
		# In subsequent rounds, Daifugo (winner of previous round) starts
		for i in range(players.size()):
			if players[i].role == PlayerRole.DAIFUGO:
				current_player_index = i
				break

func is_valid_play(cards: Array) -> bool:
	if cards.is_empty():
		return false
	
	# Handle Jokers
	var joker_count = cards.count(func(card): return card.suit == CardSuit.JOKER)
	if joker_count > 0:
		if joker_count == cards.size():  # All Jokers
			return true
		else:  # Mixed Jokers not allowed
			return false
	
	# Check if all cards have the same rank
	var first_rank = cards[0].rank
	for card in cards:
		if card.rank != first_rank:
			return false
	
	# Special rule for 8s - can be played anytime and clears the table
	if first_rank == 8:
		return true
	
	# If there are last played cards, check if new cards are higher
	if not last_played_cards.is_empty():
		if cards.size() != last_played_cards.size():
			return false
		
		# Cannot play on top of 8s
		if last_played_cards[0].rank == 8:
			return false
		
		# Handle last played Jokers
		if last_played_cards[0].suit == CardSuit.JOKER:
			return false
		
		var new_value = cards[0].get_value()
		var last_value = last_played_cards[0].get_value()
		
		if is_revolution:
			# 3s are always lowest and 2s always highest, even in revolution
			if new_value == 1 or last_value == 1:  # 3s
				return new_value < last_value
			elif new_value == 19 or last_value == 19:  # 2s
				return new_value > last_value
			else:
				return new_value < last_value
		else:
			return new_value > last_value
	
	return true

func clear_table() -> void:
	last_played_cards.clear()
	last_played_by = -1
	consecutive_passes = 0
	turn_count += 1
	emit_signal("table_cleared")

func pass_turn(player_id: int) -> void:
	consecutive_passes += 1
	emit_signal("player_passed", player_id)
	
	# If everyone has passed
	if consecutive_passes >= players.size():
		clear_table()  # Clear the table completely
		# Start new turn with the next player
		current_player_index = (player_id + 1) % players.size()
		emit_signal("current_player_changed", current_player_index)
	else:
		next_turn()

func next_turn() -> void:
	current_player_index = (current_player_index + 1) % players.size()
	emit_signal("current_player_changed", current_player_index)

func play_cards(player_id: int, cards: Array) -> bool:
	if not is_valid_play(cards):
		return false
	
	# Remove cards from player's hand
	for card in cards:
		players[player_id].hand.erase(card)
	
	last_played_cards = cards.duplicate()
	last_played_by = player_id
	consecutive_passes = 0
	
	# Special rule for 8s or Jokers - clear the table after playing
	if cards[0].rank == 8 or cards[0].suit == CardSuit.JOKER:
		clear_table()
	
	# Check for revolution (4 of a kind, except 8s and Jokers)
	if cards.size() == 4 and cards[0].rank != 8 and cards[0].suit != CardSuit.JOKER:
		is_revolution = !is_revolution
	
	# Check for round end
	if players[player_id].hand.is_empty():
		_end_round()
	else:
		# If 8 or Joker was played, current player gets another turn
		if cards[0].rank == 8 or cards[0].suit == CardSuit.JOKER:
			emit_signal("current_player_changed", current_player_index)
		else:
			next_turn()
	
	emit_signal("cards_played", player_id, cards)
	return true

func get_current_player() -> Player:
	return players[current_player_index]

func get_turn_info() -> Dictionary:
	return {
		"turn_count": turn_count,
		"current_player": current_player_index,
		"last_played_by": last_played_by,
		"consecutive_passes": consecutive_passes,
		"is_revolution": is_revolution
	}

func _end_round() -> void:
	current_state = GameState.ROUND_END
	
	# Determine rankings based on remaining cards
	var rankings = players.duplicate()
	rankings.sort_custom(func(a, b): return a.hand.size() < b.hand.size())
	
	# Assign roles and scores based on rankings
	for i in range(rankings.size()):
		var role = PlayerRole.HINMIN  # Default role
		
		if i == 0:
			role = PlayerRole.DAIFUGO
		elif i == 1 and players.size() > 3:
			role = PlayerRole.FUGO
		elif i == rankings.size() - 2 and players.size() > 3:
			role = PlayerRole.HINMIN
		elif i == rankings.size() - 1:
			role = PlayerRole.DAIHINMIN
		
		rankings[i].role = role
		# Assign score based on role
		rankings[i].add_round_score(ROLE_SCORES[role])
	
	emit_signal("round_ended", rankings)
	
	get_tree().create_timer(2.0).timeout.connect(func():
		if round_number < 3:
			round_number += 1
			_start_new_round()
		else:
			_end_game()
	)

func _start_new_round() -> void:
	last_played_cards.clear()
	consecutive_passes = 0
	last_played_by = -1
	is_revolution = false
	turn_count = 1  # Reset turn count for new round
	
	# Reset round scores but keep total scores
	for player in players:
		player.reset_round_score()
	
	_deal_cards()
	
	if round_number == 1:
		_find_starting_player_first_round()
	else:
		_find_starting_player_by_score()
	
	current_state = GameState.CARD_EXCHANGE
	_handle_card_exchange()
	
	emit_signal("game_state_changed", current_state)
	emit_signal("current_player_changed", current_player_index)
	emit_signal("table_cleared")  # Clear table at start of round

func _find_starting_player_first_round() -> void:
	# In first round, player with 3 of diamonds starts
	for i in range(players.size()):
		for card in players[i].hand:
			if card.suit == CardSuit.DIAMONDS and card.rank == 3:
				current_player_index = i
				break

func _find_starting_player_by_score() -> void:
	# Find player with highest score from previous round
	var highest_score = -999
	var highest_score_player = 0
	
	for i in range(players.size()):
		if players[i].round_score > highest_score:
			highest_score = players[i].round_score
			highest_score_player = i
	
	current_player_index = highest_score_player

func _end_game() -> void:
	current_state = GameState.GAME_END
	
	# Sort players by total score for final rankings
	var final_rankings = players.duplicate()
	final_rankings.sort_custom(func(a, b): return a.total_score > b.total_score)
	
	emit_signal("game_state_changed", current_state)
	emit_signal("game_ended", final_rankings) 
