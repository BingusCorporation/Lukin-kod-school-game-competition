extends Node2D

var zoomed_in: bool = false
var normal_zoom: float = 1.0
var zoomed_zoom: float = 2.0
var normal_position: Vector2 = Vector2.ZERO
var is_zooming: bool = false

@onready var camera: Camera2D = $Camera

func _ready():
	if camera:
		var viewport = get_viewport()
		var screen_size = viewport.get_visible_rect().size
		
		normal_position = Vector2(screen_size.x / 2, screen_size.y / 2)
		camera.position = normal_position
		camera.zoom = Vector2(normal_zoom, normal_zoom)


func _input(event: InputEvent):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			if event.pressed:
				_zoom_at_mouse(event.position)
			else:
				_reset_camera()

func _zoom_at_mouse(mouse_screen_pos: Vector2):
	if not camera:
		return
	
	var viewport = get_viewport()
	var viewport_size = viewport.get_visible_rect().size
	var camera_center = camera.global_position
	
	var mouse_world_before = camera_center + (mouse_screen_pos - viewport_size / 2) / normal_zoom
	
	camera.zoom = Vector2(zoomed_zoom, zoomed_zoom)
	
	var mouse_world_after = camera_center + (mouse_screen_pos - viewport_size / 2) / zoomed_zoom
	
	camera.position += mouse_world_before - mouse_world_after
	
	is_zooming = true

func _reset_camera():
	if not camera:
		return
	
	camera.zoom = Vector2(normal_zoom, normal_zoom)
	camera.position = normal_position
	is_zooming = false


func reset_camera():
	_reset_camera()

func get_is_zooming() -> bool:
	return is_zooming
