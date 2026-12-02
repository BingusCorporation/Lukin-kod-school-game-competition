extends Control

@onready var function_input = $FunctionInput
@onready var fire_button = $FireButton
@onready var status_label = $StatusLabel
@onready var left_button = $LeftButton
@onready var right_button = $RightButton
@onready var length_slider = $LenghtSlider
@onready var length_label = $LenghtLabel
@onready var tile = $TileMapLayer
@onready var audio_player = $AudioStreamPlayer2D
@onready var teleport_counter_label = $TeleportCounterLabel
@onready var restart_button = $RestartButton

var calculator: Node2D = null
var player: Node2D = null

var max_teleports = 3
var current_teleports = 3
var infinite_teleports = false

var teleport_sounds = [
	preload("res://sound_effekti/sans-teleport-time-jump.mp3"),
	preload("res://sound_effekti/sonic-exe-teleport.mp3"),
	preload("res://sound_effekti/teleport1_Cw1ot9l.mp3"),
	preload("res://sound_effekti/terraria-teleport-sfx.mp3"),
	preload("res://sound_effekti/timestop-teleport.mp3"),
]
var error_sound = preload("res://sound_effekti/neaktivnaia-knopka.mp3")
var click_sound = preload("res://sound_effekti/mouse-click-sound.mp3")

func _ready():
	fire_button.pressed.connect(_on_fire_pressed)
	left_button.pressed.connect(_on_left_pressed)
	right_button.pressed.connect(_on_right_pressed)
	function_input.text_changed.connect(_on_text_changed)
	restart_button.pressed.connect(_on_restart_pressed)
	
	if length_slider:
		length_slider.min_value = 20
		length_slider.max_value = 1500
		length_slider.step = 1
		length_slider.value = 400
		length_slider.value_changed.connect(_on_length_changed)
		if length_label:
			length_label.text = "Length: 400px"
	
	_update_teleport_counter()

func set_teleport_limit(limit: int):
	max_teleports = limit
	current_teleports = max_teleports
	infinite_teleports = false
	_update_teleport_counter()

func set_infinite_teleports():
	infinite_teleports = true
	max_teleports = 999
	current_teleports = 999
	_update_teleport_counter()

func _update_teleport_counter():
	if not teleport_counter_label:
		return
	
	if infinite_teleports:
		teleport_counter_label.text = "TELEPORTS: ∞"
		teleport_counter_label.modulate = Color(0.5, 1, 0.5, 1)
	else:
		teleport_counter_label.text = "TELEPORTS: " + str(current_teleports) + "/" + str(max_teleports)
		if current_teleports <= 0:
			teleport_counter_label.modulate = Color(1, 0.3, 0.3, 1)
		elif current_teleports <= max_teleports / 2:
			teleport_counter_label.modulate = Color(1, 0.7, 0.2, 1)
		else:
			teleport_counter_label.modulate = Color(0.5, 1, 0.5, 1)

func reset_teleports():
	if infinite_teleports:
		current_teleports = 999
	else:
		current_teleports = max_teleports
	_update_teleport_counter()
	
	fire_button.disabled = false
	function_input.editable = true
	left_button.disabled = false
	right_button.disabled = false
	if length_slider:
		length_slider.editable = true

func _on_restart_pressed():
	reset_teleports()
	get_tree().reload_current_scene()

func _on_length_changed(value: float):
	if calculator:
		calculator.set_graph_length(value)
		if length_label:
			length_label.text = "Length: %dpx" % value
		if function_input and player:
			calculator.update_graph(function_input.text, player.position)
			_update_status()

func _on_text_changed(new_text: String):
	if calculator and player:
		calculator.update_graph(new_text, player.position)
		_update_status()

func _update_status():
	if not calculator:
		return
	
	var is_valid = calculator.is_valid
	var has_collision = calculator.has_collision
	var result = calculator._get_result()
	var error_msg = result.get("error", "")
	
	if not infinite_teleports and current_teleports <= 0:
		status_label.text = "NO TELEPORTS LEFT!"
		status_label.modulate = Color(1, 0.3, 0.3)
		fire_button.disabled = true
	elif not is_valid:
		status_label.text = " " + error_msg
		status_label.modulate = Color(1, 0.5, 0.5)
		fire_button.disabled = true
	elif has_collision:
		status_label.text = "Path hits a wall! Cannot teleport."
		status_label.modulate = Color(1, 0.5, 0)
		fire_button.disabled = true
	else:
		if infinite_teleports:
			status_label.text = "Path clear - Unlimited teleports"
		else:
			status_label.text = "Path clear - " + str(current_teleports) + " teleports left"
		status_label.modulate = Color(0.5, 1, 0.5)
		fire_button.disabled = false
	
	_update_button_styles()

func _update_button_styles():
	if not calculator:
		return
	
	left_button.remove_theme_stylebox_override("normal")
	right_button.remove_theme_stylebox_override("normal")
	
	if not calculator.using_right_side:
		var style = StyleBoxFlat.new()
		style.bg_color = Color(0.3, 0.9, 0.3, 0.8)
		left_button.add_theme_stylebox_override("normal", style)
	else:
		var style = StyleBoxFlat.new()
		style.bg_color = Color(0.3, 0.6, 1, 0.8)
		right_button.add_theme_stylebox_override("normal", style)

func _on_left_pressed():
	if calculator and (infinite_teleports or current_teleports > 0):
		calculator.set_direction(false)
		_update_status()
		_play_click_sound()

func _on_right_pressed():
	if calculator and (infinite_teleports or current_teleports > 0):
		calculator.set_direction(true)
		_update_status()
		_play_click_sound()

func _on_fire_pressed():
	if not calculator or not player or not calculator.can_execute():
		_play_error_sound()
		return
	
	if not infinite_teleports and current_teleports <= 0:
		_play_error_sound()
		return
	
	if not infinite_teleports:
		current_teleports -= 1
		_update_teleport_counter()
	
	_play_random_teleport_sound()
	
	fire_button.disabled = true
	function_input.editable = false
	left_button.disabled = true
	right_button.disabled = true
	if length_slider:
		length_slider.editable = false
	status_label.text = "Drawing path..."
	status_label.modulate = Color(1, 1, 0.5)
	
	if not calculator.graph_finished.is_connected(_on_graph_finished):
		calculator.graph_finished.connect(_on_graph_finished)
	
	await get_tree().process_frame
	calculator.execute_graph()

func _on_graph_finished(end_position: Vector2):
	print("Graph finished, moving player to: ", end_position)
	
	player.position = end_position
	
	function_input.text = ""
	
	fire_button.disabled = false
	function_input.editable = true
	left_button.disabled = false
	right_button.disabled = false
	if length_slider:
		length_slider.editable = true
	
	calculator.update_graph("", player.position)
	
	if calculator.graph_finished.is_connected(_on_graph_finished):
		calculator.graph_finished.disconnect(_on_graph_finished)
	
	_update_status()
	
	if not infinite_teleports and current_teleports <= 0:
		status_label.text = "NO TELEPORTS LEFT!"
		status_label.modulate = Color(1, 0.5, 0)

func setup(calc_node, player_node):
	calculator = calc_node
	player = player_node
	_update_status()

func _play_click_sound():
	if audio_player and click_sound:
		audio_player.stream = click_sound
		audio_player.play()

func _play_error_sound():
	if audio_player and error_sound:
		audio_player.stream = error_sound
		audio_player.play()

func _play_random_teleport_sound():
	if not audio_player or teleport_sounds.is_empty():
		return
	
	var random_index = randi() % teleport_sounds.size()
	audio_player.stream = teleport_sounds[random_index]
	audio_player.play()
