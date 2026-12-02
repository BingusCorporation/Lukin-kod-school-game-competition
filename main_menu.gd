extends Control

static var intro_played = false

@onready var start_button = $StartButton
@onready var credits_button = $CreditsButton
@onready var quit_button = $QuitButton
@onready var credits_panel = $CreditsPanel
@onready var credits_text = $CreditsPanel/RichTextLabel
@onready var close_button = $CreditsPanel/CloseButton
@onready var animated_background = $AnimatedSprite2D
@onready var audio_player = $AudioStreamPlayer2D
@onready var level_select = $LevelSelect
@onready var black_rect = $BlackRect
@onready var flash_rect = $FlashRect
@onready var player = $Player

var intro_complete = false
var flash_count = 0
var flash_timer: Timer
var flash_sizes = [0.25, 0.33, 0.5, 1.0]
var flash_alphas = [0.5, 0.6, 0.7, 1.0]

func _ready():
	credits_text.bbcode_enabled = true
	_connect_button_signals()
	
	level_select.hide()
	credits_panel.hide()
	
	if not intro_played:
		if animated_background is Control:
			animated_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
		
		black_rect.color = Color.BLACK
		black_rect.show()
		black_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		
		flash_rect.anchor_left = 0.5
		flash_rect.anchor_top = 0.5
		flash_rect.anchor_right = 0.5
		flash_rect.anchor_bottom = 0.5
		flash_rect.color = Color.WHITE
		
		_hide_all()
		_start_intro_sequence()
		intro_played = true
	else:
		_show_menu_immediately()

func _show_menu_immediately():
	level_select.hide()
	credits_panel.hide()
	
	if black_rect:
		black_rect.queue_free()
	if flash_rect:
		flash_rect.queue_free()
	if player:
		player.queue_free()
	
	animated_background.z_index = -1
	animated_background.show()
	
	start_button.show()
	credits_button.show()
	quit_button.show()
	
	_style_button(start_button, "START")
	_style_button(credits_button, "CREDITS")
	
	_setup_animated_background()
	_play_background_music()
	
	intro_complete = true

func _connect_button_signals():
	if not start_button.pressed.is_connected(_on_start_pressed):
		start_button.pressed.connect(_on_start_pressed)
	if not credits_button.pressed.is_connected(_on_credits_pressed):
		credits_button.pressed.connect(_on_credits_pressed)
	if not quit_button.pressed.is_connected(_on_quit_pressed):
		quit_button.pressed.connect(_on_quit_pressed)
	if not close_button.pressed.is_connected(_on_close_credits_pressed):
		close_button.pressed.connect(_on_close_credits_pressed)

func _hide_all():
	start_button.hide()
	credits_button.hide()
	quit_button.hide()
	level_select.hide()
	animated_background.hide()
	credits_panel.hide()
	flash_rect.hide()
	player.hide()
	black_rect.show()

func _start_intro_sequence():
	var screen_center = get_viewport().get_visible_rect().size / 2
	player.position = Vector2(-100, screen_center.y)
	player.show()
	player.start_idle_animation_forced()
	
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_QUAD)
	tween.tween_property(player, "position", Vector2(screen_center.x, screen_center.y), 1.8)
	tween.tween_callback(_on_player_reached_center)

func _on_player_reached_center():
	player.start_charging_animation()
	
	flash_timer = Timer.new()
	flash_timer.wait_time = 1.2
	flash_timer.one_shot = false
	add_child(flash_timer)
	flash_timer.timeout.connect(_trigger_flash)
	flash_timer.start()

func _trigger_flash():
	if flash_count >= flash_sizes.size():
		return
		
	var current_size = flash_sizes[flash_count]
	var current_alpha = flash_alphas[flash_count]
	
	var screen_size = get_viewport().get_visible_rect().size
	var rect_width = screen_size.x * current_size
	var rect_height = screen_size.y * current_size
	
	flash_rect.size = Vector2(rect_width, rect_height)
	flash_rect.position = Vector2(
		(screen_size.x - rect_width) / 2,
		(screen_size.y - rect_height) / 2
	)
	
	flash_rect.show()
	flash_rect.modulate.a = 0
	
	var tween_in = create_tween()
	tween_in.tween_property(flash_rect, "modulate:a", current_alpha, 0.3)
	
	await get_tree().create_timer(0.4).timeout
	
	var tween_out = create_tween()
	tween_out.tween_property(flash_rect, "modulate:a", 0.0, 0.3)
	await tween_out.finished
	
	flash_rect.hide()
	_play_flash_sound()
	
	flash_count += 1
	
	if flash_count >= flash_sizes.size():
		flash_timer.stop()
		_complete_intro()

func _play_flash_sound():
	if audio_player:
		var flash_sound = preload("res://sound_effekti/laserr-[AudioTrimmer.com].mp3")
		audio_player.stream = flash_sound
		audio_player.play()

func _complete_intro():
	var screen_size = get_viewport().get_visible_rect().size
	flash_rect.size = screen_size
	flash_rect.position = Vector2(0, 0)
	flash_rect.show()
	flash_rect.modulate.a = 0
	
	var tween = create_tween()
	tween.tween_property(flash_rect, "modulate:a", 1.0, 0.4)
	tween.tween_callback(_hide_intro_and_show_menu)

func _hide_intro_and_show_menu():
	level_select.hide()
	credits_panel.hide()
	
	black_rect.queue_free()
	flash_rect.queue_free()
	player.queue_free()
	
	animated_background.z_index = -1
	animated_background.show()
	
	start_button.show()
	credits_button.show()
	quit_button.show()
	
	_style_button(start_button, "START")
	_style_button(credits_button, "CREDITS")
	
	_setup_animated_background()
	_play_background_music()
	
	if flash_timer:
		flash_timer.queue_free()
	
	intro_complete = true

func _style_button(button: TextureButton, text: String):
	for child in button.get_children():
		child.queue_free()
		
	if text != "":
		var label = Label.new()
		label.text = text
		label.add_theme_color_override("font_color", Color.BLACK)
		label.add_theme_font_size_override("font_size", 32)
		label.add_theme_color_override("font_shadow_color", Color.WHITE)
		label.add_theme_constant_override("shadow_offset_x", 1)
		label.add_theme_constant_override("shadow_offset_y", 1)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.anchors_preset = Control.PRESET_FULL_RECT
		label.position = Vector2(25, 0)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(label)
		
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.disabled = false

func _setup_animated_background():
	if animated_background:
		animated_background.play("default")

func _play_background_music():
	if audio_player:
		var menu_music = preload("res://sound_effekti/PARRY OST - Menu.mp3")
		audio_player.stream = menu_music
		audio_player.play()
		if not audio_player.finished.is_connected(_on_music_finished):
			audio_player.finished.connect(_on_music_finished)

func _on_music_finished():
	if audio_player:
		audio_player.play()

func _on_start_pressed():
	if intro_complete:
		level_select.show()

func _on_credits_pressed():
	if intro_complete:
		credits_text.text = """
[center][color=black][b]ULTRAWAVE[/b][/color][/center]

[center][color=black]Made By: [b]Ilija Jovanovic and Anja Videnovic[/b][/color][/center]

[center][color=black]Lukin kod 2026.[/color][/center]
"""
		credits_panel.show()
		var tween = create_tween()
		credits_panel.modulate.a = 0
		tween.tween_property(credits_panel, "modulate:a", 1.0, 0.3)

func _on_close_credits_pressed():
	var tween = create_tween()
	tween.tween_property(credits_panel, "modulate:a", 0.0, 0.3)
	await tween.finished
	credits_panel.hide()
	credits_panel.modulate.a = 1.0

func _on_quit_pressed():
	get_tree().quit()
