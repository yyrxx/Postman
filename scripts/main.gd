extends Node2D

@onready var level: Node2D = $Level1
@onready var player: CharacterBody2D = $Player
@onready var ghost: AnimatableBody2D = $Ghost
@onready var ghost_recorder: Node = $GhostRecorder
@onready var touch_controls: CanvasLayer = $TouchControls
@onready var hint_label: Label = $HUD/HintLabel

var _level_finished: bool = false


func _ready() -> void:
	level.letter_delivered.connect(_on_letter_delivered)
	touch_controls.rewind_pressed.connect(_on_rewind_pressed)
	touch_controls.restart_pressed.connect(_on_restart_pressed)
	touch_controls.set_rewind_enabled(true)
	_start_fresh_run()


func _physics_process(_delta: float) -> void:
	if _level_finished:
		return
	ghost_recorder.record_frame(player.global_position, player.facing_direction)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("rewind"):
		_on_rewind_pressed()
	elif event.is_action_pressed("restart"):
		_on_restart_pressed()


func _start_fresh_run() -> void:
	_level_finished = false
	touch_controls.release_all()
	touch_controls.set_rewind_enabled(true)
	level.reset_level()
	ghost.clear()
	ghost_recorder.start_recording()
	player.set_physics_process(true)
	player.reset_to(level.get_spawn_position())
	hint_label.text = "اصعد إلى الزر الذهبي ثم اضغط «إعادة الزمن»!"


func _on_rewind_pressed() -> void:
	if _level_finished or not ghost_recorder.has_frames():
		return
	touch_controls.release_all()
	var saved_run: Dictionary = ghost_recorder.commit_and_restart()
	var saved_positions: PackedVector2Array = saved_run["positions"]
	var saved_facings: PackedInt32Array = saved_run["facings"]
	level.reset_level()
	ghost.start_playback(saved_positions, saved_facings)
	player.reset_to(level.get_spawn_position())
	hint_label.text = "الشبح يتجه للزر — اعبر الباب وسلّم الرسالة!"


func _on_restart_pressed() -> void:
	_start_fresh_run()


func _on_letter_delivered() -> void:
	if _level_finished:
		return
	_level_finished = true
	touch_controls.release_all()
	touch_controls.set_rewind_enabled(false)
	player.set_physics_process(false)
	hint_label.text = "تم تسليم الرسالة بنجاح! اضغط «إعادة» للعب مجدداً"