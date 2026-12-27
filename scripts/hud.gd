extends CanvasLayer

signal retry_pressed

const COLOR_BAR_NORMAL: Color = Color(0.94, 0.72, 0.18, 1.0)
const COLOR_BAR_LOW: Color = Color(0.94, 0.34, 0.28, 1.0)
const COLOR_WIN_BORDER: Color = Color(0.26, 0.84, 0.5, 1.0)
const COLOR_LOSE_BORDER: Color = Color(0.94, 0.36, 0.3, 1.0)

@onready var timer_label: Label = $Root/TimerCard/Margin/VBox/TopRow/TimerLabel
@onready var timer_bar: ProgressBar = $Root/TimerCard/Margin/VBox/TimeBar
@onready var status_label: Label = $Root/StatusCard/Margin/StatusLabel
@onready var overlay: ColorRect = $Root/Overlay
@onready var overlay_card: PanelContainer = $Root/Overlay/Center/Card
@onready var overlay_title: Label = $Root/Overlay/Center/Card/Margin/VBox/TitleLabel
@onready var overlay_detail: Label = $Root/Overlay/Center/Card/Margin/VBox/DetailLabel
@onready var retry_button: Button = $Root/Overlay/Center/Card/Margin/VBox/RetryButton

var _bar_fill_style: StyleBoxFlat
var _card_style: StyleBoxFlat
var _pulse_time: float = 0.0
var _is_low_time: bool = false


func _ready() -> void:
	_bar_fill_style = timer_bar.get_theme_stylebox("fill").duplicate() as StyleBoxFlat
	timer_bar.add_theme_stylebox_override("fill", _bar_fill_style)

	_card_style = overlay_card.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
	overlay_card.add_theme_stylebox_override("panel", _card_style)

	retry_button.pressed.connect(func() -> void: retry_pressed.emit())
	hide_overlay()


func _process(delta: float) -> void:
	if not _is_low_time or overlay.visible:
		timer_label.modulate = Color(1, 1, 1, 1)
		return
	_pulse_time += delta
	var pulse: float = 0.65 + 0.35 * sin(_pulse_time * 10.0)
	timer_label.modulate = Color(1.0, pulse, pulse, 1.0)


func update_timer(time_left: float, total_time: float) -> void:
	timer_label.text = "%.1f" % maxf(time_left, 0.0)
	var ratio: float = clampf(time_left / maxf(total_time, 0.01), 0.0, 1.0)
	timer_bar.value = ratio * 100.0
	_is_low_time = time_left <= 6.0 and time_left > 0.0
	if _bar_fill_style != null:
		_bar_fill_style.bg_color = COLOR_BAR_LOW if time_left <= 6.0 else COLOR_BAR_NORMAL


func set_status(text: String) -> void:
	status_label.text = text


func show_win(time_left: float) -> void:
	_is_low_time = false
	overlay_title.text = "تم تسليم الرسالة!"
	overlay_title.add_theme_color_override("font_color", Color(0.45, 0.96, 0.66, 1.0))
	overlay_detail.text = "الوقت المتبقي: %.1f ثانية" % maxf(time_left, 0.0)
	retry_button.text = "العب مجدداً"
	if _card_style != null:
		_card_style.border_color = COLOR_WIN_BORDER
	overlay.visible = true


func show_lose() -> void:
	_is_low_time = false
	overlay_title.text = "انتهى الوقت!"
	overlay_title.add_theme_color_override("font_color", Color(1.0, 0.56, 0.5, 1.0))
	overlay_detail.text = "استعن بالشبح لإبقاء الباب مفتوحاً قبل نفاد الوقت"
	retry_button.text = "إعادة المحاولة"
	if _card_style != null:
		_card_style.border_color = COLOR_LOSE_BORDER
	overlay.visible = true


func hide_overlay() -> void:
	overlay.visible = false