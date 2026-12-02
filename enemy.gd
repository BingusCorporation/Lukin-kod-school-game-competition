extends Area2D

signal enemy_collected(body)

@onready var collision_shape = $CollisionShape2D
@onready var sprite = $Sprite2D
@onready var audio_player = $AudioStreamPlayer2D

var is_collected = false
var shrink_speed = 2.0
var current_scale = 1.0
var is_shaking = false
var shake_duration = 0.5
var shake_timer = 0.0
var original_position = Vector2.ZERO
var shake_intensity = 5.0

var collect_sounds = [
	preload("res://sound_effekti/chicken-on-tree-screaming.mp3")
]

func _ready():
	body_entered.connect(_on_body_entered)
	original_position = position

func _on_body_entered(body):
	if is_collected or is_shaking:
		return
	
	if body.name == "main_guy" or body.is_in_group("player"):
		is_collected = true
		collision_shape.set_deferred("disabled", true)
		
		enemy_collected.emit(body)
		
		_play_random_collect_sound()
		_start_shake()

func _start_shake():
	is_shaking = true
	shake_timer = shake_duration

func _process(delta):
	if is_shaking:
		shake_timer -= delta
		
		if shake_timer > 0:
			var offset_x = randf_range(-shake_intensity, shake_intensity)
			var offset_y = randf_range(-shake_intensity, shake_intensity)
			position = original_position + Vector2(offset_x, offset_y)
		else:
			position = original_position
			is_shaking = false
	elif is_collected:
		current_scale -= shrink_speed * delta
		current_scale = max(current_scale, 0)
		scale = Vector2(current_scale, current_scale)
		
		if current_scale <= 0.05:
			queue_free()

func _play_random_collect_sound():
	if audio_player and collect_sounds.size() > 0:
		var random_index = randi() % collect_sounds.size()
		audio_player.stream = collect_sounds[random_index]
		audio_player.play()
