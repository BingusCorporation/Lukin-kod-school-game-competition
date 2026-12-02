extends CharacterBody2D

@onready var animated_sprite = $AnimatedSprite2D
@onready var line_edit: LineEdit = null

var is_touching_enemy = false

func _ready():
	var parent = get_parent()
	while parent and not line_edit:
		if parent.has_node("GraphUI") and parent.get_node("GraphUI").has_node("FunctionInput"):
			line_edit = parent.get_node("GraphUI/FunctionInput")
			break
		parent = parent.get_parent()
	
	start_idle_animation()

func _process(_delta):
	if not line_edit:
		return
	
	if not line_edit.text.strip_edges().is_empty() or is_touching_enemy:
		if animated_sprite.animation != "charging":
			animated_sprite.play("charging")
	else:
		if animated_sprite.animation == "charging":
			animated_sprite.play("idle")

func start_idle_animation():
	if animated_sprite:
		animated_sprite.play("idle")

func _on_enemy_area_entered(_enemy_area):
	is_touching_enemy = true

func _on_enemy_area_exited(_enemy_area):
	is_touching_enemy = false

func start_charging_animation():
	if animated_sprite:
		animated_sprite.play("charging")

func start_idle_animation_forced():
	if animated_sprite:
		animated_sprite.play("idle")
