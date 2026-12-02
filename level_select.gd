extends Node2D

var number_button_position = Vector2(0, -10)
var text_button_position = Vector2(0, -10)

func _ready():
	$Sandbox_button.pressed.connect(_on_sandbox_pressed)
	$Tutorial_button.pressed.connect(_on_tutorial_pressed)
	$Level_1_button.pressed.connect(_on_level_1_pressed)
	$Level_2_button.pressed.connect(_on_level_2_pressed)
	$Level_3_button.pressed.connect(_on_level_3_pressed)
	$Level_4_button.pressed.connect(_on_level_4_pressed)
	$Level_5_button.pressed.connect(_on_level_5_pressed)
	$Level_6_button.pressed.connect(_on_level_6_pressed)
	
	_style_button($Sandbox_button, "SANDBOX", 36, text_button_position)
	_style_button($Tutorial_button, "TUTORIAL", 36, text_button_position)
	_style_button($Level_1_button, "1", 48, number_button_position)
	_style_button($Level_2_button, "2", 48, number_button_position)
	_style_button($Level_3_button, "3", 48, number_button_position)
	_style_button($Level_4_button, "4", 48, number_button_position)
	_style_button($Level_5_button, "5", 48, number_button_position)
	_style_button($Level_6_button, "6", 48, number_button_position)

func _style_button(button: TextureButton, text: String, font_size: int, offset: Vector2):
	for child in button.get_children():
		child.queue_free()
	
	var label = Label.new()
	label.text = text
	label.add_theme_color_override("font_color", Color.BLACK)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_shadow_color", Color.WHITE)
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	
	label.anchor_left = 0.0
	label.anchor_top = 0.0
	label.anchor_right = 1.0
	label.anchor_bottom = 1.0
	label.offset_left = 0
	label.offset_top = 0
	label.offset_right = 0
	label.offset_bottom = 0
	
	label.position = offset
	
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	button.add_child(label)

func _on_sandbox_pressed():
	get_tree().change_scene_to_file("res://levels/sandbox.tscn")

func _on_tutorial_pressed():
	get_tree().change_scene_to_file("res://levels/tutorial.tscn")

func _on_level_1_pressed():
	get_tree().change_scene_to_file("res://levels/level_1.tscn")

func _on_level_2_pressed():
	get_tree().change_scene_to_file("res://levels/level_2.tscn")

func _on_level_3_pressed():
	get_tree().change_scene_to_file("res://levels/level_3.tscn")

func _on_level_4_pressed():
	get_tree().change_scene_to_file("res://levels/level_4.tscn")

func _on_level_5_pressed():
	get_tree().change_scene_to_file("res://levels/level_5.tscn")

func _on_level_6_pressed():
	get_tree().change_scene_to_file("res://levels/level_6.tscn")
