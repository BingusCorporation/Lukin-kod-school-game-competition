extends Node2D

@onready var tutorial_popup = $TutorialPopup
@onready var player = $main_guy
@onready var walls = $Wall
@onready var calculator = $GraphCalculator
@onready var ui = $GraphUI
@onready var zoom_controller = $ZoomController
@onready var background_music = $AudioStreamPlayer2D
@onready var pause_menu = $PauseMenu
@onready var function_gallery = $FunctionGallery
@onready var gallery_button = $GalleryButton

var level_id = 0
var current_level_path = "res://levels/sandbox.tscn"

func _ready():
	if pause_menu:
		pause_menu.current_level_path = current_level_path
	ui.set_infinite_teleports()
	if function_gallery and gallery_button:
		function_gallery.set_gallery_button(gallery_button)
	
	calculator.wall_tilemap = walls
	
	_play_background_music()
	
	calculator.player_node = player
	
	ui.setup(calculator, player)
	
	calculator.update_graph("", player.position)
	
	await get_tree().process_frame
	tutorial_popup.show_tutorial(level_id)

func _play_background_music():
	if background_music:
		background_music.play()
		background_music.finished.connect(_on_music_finished)

func _on_music_finished():
	if background_music:
		background_music.play()
