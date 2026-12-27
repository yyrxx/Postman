extends Control

@onready var info_label: Label = $CenterContainer/Card/Margin/VBox/InfoLabel


func _ready() -> void:
	get_viewport().size_changed.connect(_update_screen_info)
	_update_screen_info()


func _update_screen_info() -> void:
	var vp_size: Vector2i = DisplayServer.window_get_size()
	var orientation_text: String = "أفقي" if vp_size.x >= vp_size.y else "عمودي"
	var os_name: String = OS.get_name()
	info_label.text = "النظام: %s | الدقة: %dx%d | الاتجاه: %s" % [
		os_name,
		vp_size.x,
		vp_size.y,
		orientation_text,
	]