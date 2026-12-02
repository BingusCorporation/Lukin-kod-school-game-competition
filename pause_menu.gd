extends CanvasLayer

@onready var panel = $Panel
@onready var resume_button = $Panel/ResumeButton
@onready var restart_button = $Panel/RestartButton
@onready var menu_button = $Panel/MenuButton

var is_visible = false
var current_level_path = ""
var can_toggle = true

func _ready():
	panel.hide()
	
	resume_button.pressed.connect(_on_resume_pressed)
	restart_button.pressed.connect(_on_restart_pressed)
	menu_button.pressed.connect(_on_menu_pressed)
	
	_style_button(restart_button, "RESTART")
	_style_button(menu_button, "MAIN MENU")
	
	panel.self_modulate = Color(0, 0, 0, 0.85)
	
	panel.mouse_filter = Control.MOUSE_FILTER_STOP

func _style_button(button: TextureButton, text: String):
	for child in button.get_children():
		if child is Label:
			child.queue_free()
	
	var label = Label.new()
	label.text = text
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_font_size_override("font_size", 28)
	label.add_theme_color_override("font_shadow_color", Color.BLACK)
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.anchors_preset = Control.PRESET_FULL_RECT
	button.add_child(label)

func show_pause_menu(level_path: String):
	current_level_path = level_path
	panel.show()
	is_visible = true
	print("Pause menu shown")

func hide_pause_menu():
	panel.hide()
	is_visible = false
	print("Pause menu hidden")

func _on_resume_pressed():
	print("Resume pressed")
	hide_pause_menu()

func _on_restart_pressed():
	print("Restart pressed")
	hide_pause_menu()
	get_tree().change_scene_to_file(current_level_path)

func _on_menu_pressed():
	print("Menu pressed")
	hide_pause_menu()
	get_tree().change_scene_to_file("res://important/main_menu.tscn")

func _input(event):
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.keycode == KEY_ESCAPE):
		if can_toggle:
			can_toggle = false
			print("ESC pressed - is_visible: ", is_visible)
			
			if is_visible:
				hide_pause_menu()
			else:
				show_pause_menu(current_level_path)
			
			await get_tree().create_timer(0.2).timeout
			can_toggle = true
