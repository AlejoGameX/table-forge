extends CanvasLayer

# HUD: título, dica, FPS, prompt de interação e caixa de diálogo do NPC.

onready var dialog: Panel = $Root/Dialog
onready var dialog_text: Label = $Root/Dialog/Text
onready var fps_label: Label = $Root/Fps
onready var prompt: Label = $Root/Prompt
onready var dialog_tween: Tween = $DialogTween

var _dialog_time_left := 0.0


func _ready() -> void:
	dialog.visible = false
	prompt.visible = false
	fps_label.text = "FPS: 0"


func _process( delta: float ) -> void:
	fps_label.text = "FPS: %d" % Engine.get_frames_per_second()

	if dialog.visible:
		_dialog_time_left -= delta
		if _dialog_time_left <= 0.0:
			hide_dialog()


func show_dialog( text: String, seconds := 5.0 ) -> void:
	dialog_text.text = text
	_dialog_time_left = seconds
	dialog.visible = true
	prompt.visible = false

	dialog_tween.stop_all()
	dialog.modulate = Color( 1, 1, 1, 0 )
	dialog.rect_scale = Vector2( 0.92, 0.92 )
	dialog_tween.interpolate_property( dialog, "modulate", Color( 1, 1, 1, 0 ), Color( 1, 1, 1, 1 ), 0.16, Tween.TRANS_QUAD, Tween.EASE_OUT )
	dialog_tween.interpolate_property( dialog, "rect_scale", Vector2( 0.92, 0.92 ), Vector2.ONE, 0.20, Tween.TRANS_BACK, Tween.EASE_OUT )
	dialog_tween.start()


func hide_dialog() -> void:
	dialog.visible = false
	_dialog_time_left = 0.0


func is_dialog_visible() -> bool:
	return dialog.visible


func set_prompt_visible( value: bool ) -> void:
	prompt.visible = value and not dialog.visible
