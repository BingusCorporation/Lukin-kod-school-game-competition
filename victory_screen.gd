extends CanvasLayer

@onready var panel = $Panel
@onready var victory_label = $Panel/VictoryLabel
@onready var message_label = $Panel/MessageLabel
@onready var level_select_button = $Panel/LevelSelectButton
@onready var next_level_button = $Panel/NextLevelButton
@onready var audio_player = $AudioStreamPlayer2D

var current_level = 1
var next_level_id = 2
var victory_timer: Timer

func _ready():
	panel.hide()
	victory_timer = Timer.new()
	victory_timer.one_shot = true
	add_child(victory_timer)
	victory_timer.timeout.connect(_show_victory_screen)
	
	level_select_button.pressed.connect(_on_level_select_pressed)
	next_level_button.pressed.connect(_on_next_level_pressed)
	
	panel.self_modulate = Color(0, 0, 0, 0.85)
	
	_style_buttons()
	_style_text()

func _style_buttons():
	var level_select_label = _create_button_label("MAIN MENU", Vector2(0, 25))
	level_select_button.add_child(level_select_label)
	
	var next_level_label = _create_button_label("NEXT LEVEL", Vector2(0, 25))
	next_level_button.add_child(next_level_label)

func _create_button_label(text: String, position: Vector2) -> Label:
	var label = Label.new()
	label.text = text
	label.add_theme_color_override("font_color", Color.BLACK)
	label.add_theme_font_size_override("font_size", 24)
	label.add_theme_color_override("font_shadow_color", Color.WHITE)
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)
	
	label.position = position
	
	return label

func _style_text():
	victory_label.label_settings = LabelSettings.new()
	victory_label.label_settings.font_color = Color(1, 0.9, 0.3, 1.0)
	victory_label.label_settings.font_size = 72

	message_label.label_settings = LabelSettings.new()
	message_label.label_settings.font_color = Color.BLACK
	message_label.label_settings.font_size = 32

func show_victory(level_id: int, reached_enemy: bool = true):
	if not reached_enemy:
		return
	
	current_level = level_id
	next_level_id = level_id + 1
	
	if current_level == 100:
		_update_button_text("LEVEL 1")
	elif current_level == 6:
		_update_button_text("PLAY AGAIN")
	else:
		_update_button_text("NEXT LEVEL")
	
	victory_timer.start(3.0)

func _update_button_text(text: String):
	for child in next_level_button.get_children():
		if child is Label:
			child.text = text

func _show_victory_screen():
	if current_level == 100:
		victory_label.text = "TUTORIAL COMPLETE!"
		message_label.text = "Great job! You've mastered the basics!"
	elif current_level == 6:
		victory_label.text = "VICTORY!"
		message_label.text = "Congratulations! You've completed all levels!\nYou are a true Graph Master!"
	else:
		victory_label.text = "LEVEL COMPLETE!"
		message_label.text = "Success! You reached the enemy!"
	
	_play_victory_sound()
	panel.show()

func _play_victory_sound():
	if audio_player:
		audio_player.play()

func _on_level_select_pressed():
	get_tree().change_scene_to_file("res://important/main_menu.tscn")

func _on_next_level_pressed():
	if current_level == 100:
		get_tree().change_scene_to_file("res://levels/level_1.tscn")
	elif current_level == 6:
		get_tree().change_scene_to_file("res://important/main_menu.tscn")
	else:
		var next_level_path = "res://levels/level_" + str(next_level_id) + ".tscn"
		get_tree().change_scene_to_file(next_level_path)
