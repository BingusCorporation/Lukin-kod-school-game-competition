extends Node2D

@onready var player = $main_guy
@onready var walls = $Wall
@onready var calculator = $GraphCalculator
@onready var ui = $GraphUI
@onready var zoom_controller = $ZoomController
@onready var tutorial_popup = $TutorialPopup
@onready var background_music = $AudioStreamPlayer2D
@onready var enemy = $Enemy
@onready var victory_screen = $VictoryScreen
@onready var pause_menu = $PauseMenu 
var teleport_limit = 1;
var level_id = 5
var current_level_path = "res://levels/level_5.tscn"

func _ready():
	if pause_menu:
		pause_menu.current_level_path = current_level_path
	else:
		print("ERROR: PauseMenu not found!")
	ui.set_teleport_limit(teleport_limit)
	_play_background_music()
	
	enemy.body_entered.connect(_on_enemy_collected)
	
	calculator.wall_tilemap = walls
	
	calculator.player_node = player
	
	ui.setup(calculator, player)
	
	calculator.update_graph("", player.position)
	
	await get_tree().process_frame
	tutorial_popup.show_tutorial(level_id)

func _on_enemy_collected(body):
	if body == player:
		print("Enemy reached! Showing victory screen...")
		victory_screen.show_victory(level_id)

func _play_background_music():
	if background_music:
		background_music.play()
		background_music.finished.connect(_on_music_finished)

func _on_music_finished():
	if background_music:
		background_music.play()
