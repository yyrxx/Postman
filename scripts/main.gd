extends Node2D

@onready var player: CharacterBody2D = $Player
@onready var spawn_point: Marker2D = $SpawnPoint
@onready var touch_controls: CanvasLayer = $TouchControls


func _ready() -> void:
	touch_controls.restart_pressed.connect(_on_restart_pressed)
	player.reset_to(spawn_point.global_position)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		_on_restart_pressed()


func _on_restart_pressed() -> void:
	touch_controls.release_all()
	player.reset_to(spawn_point.global_position)