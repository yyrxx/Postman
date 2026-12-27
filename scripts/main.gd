extends Node2D

@onready var player: CharacterBody2D = $Player
@onready var ghost: AnimatableBody2D = $Ghost
@onready var ghost_recorder: Node = $GhostRecorder
@onready var spawn_point: Marker2D = $SpawnPoint
@onready var touch_controls: CanvasLayer = $TouchControls
@onready var hint_label: Label = $HUD/HintLabel


func _ready() -> void:
	touch_controls.rewind_pressed.connect(_on_rewind_pressed)
	touch_controls.restart_pressed.connect(_on_restart_pressed)
	touch_controls.set_rewind_enabled(true)
	_start_fresh_run()


func _physics_process(_delta: float) -> void:
	ghost_recorder.record_frame(player.global_position, player.facing_direction)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("rewind"):
		_on_rewind_pressed()
	elif event.is_action_pressed("restart"):
		_on_restart_pressed()


func _start_fresh_run() -> void:
	touch_controls.release_all()
	ghost.clear()
	ghost_recorder.start_recording()
	player.reset_to(spawn_point.global_position)
	hint_label.text = "المرحلة 3: تحرّك ثم اضغط «إعادة الزمن» لإنشاء الشبح"


func _on_rewind_pressed() -> void:
	if not ghost_recorder.has_frames():
		return
	touch_controls.release_all()
	var saved_run: Dictionary = ghost_recorder.commit_and_restart()
	var saved_positions: PackedVector2Array = saved_run["positions"]
	var saved_facings: PackedInt32Array = saved_run["facings"]
	ghost.start_playback(saved_positions, saved_facings)
	player.reset_to(spawn_point.global_position)
	hint_label.text = "الشبح يعيد محاولتك السابقة — جرّب الوقوف فوقه!"


func _on_restart_pressed() -> void:
	_start_fresh_run()