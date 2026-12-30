extends CanvasLayer

# HUD responsiva: titulo, dica, FPS, prompt, dialogo e controles touch.
# Mobile: joystick virtual (metade esquerda) + botoes FALAR/REINICIAR
# grandes e tocaveis. Desktop: teclado segue igual e os comandos de
# celular nunca aparecem, mesmo em PC com tela sensivel ao toque.

signal interact_pressed
signal restart_pressed

onready var root: Control = $Root
onready var dialog: Panel = $Root/Dialog
onready var dialog_text: Label = $Root/Dialog/Text
onready var fps_label: Label = $Root/Fps
onready var prompt: Label = $Root/Prompt
onready var hint: Label = $Root/Hint
onready var title: Label = $Root/Title
onready var dialog_tween: Tween = $DialogTween

var _dialog_time_left := 0.0
var _prompt_action := ""
var _touch_mode := false
var _move_vector := Vector2.ZERO
var _joy_touch_id := -1
var _joy_mouse := false
var _joy_center := Vector2.ZERO
var _joy_knob := Vector2.ZERO
var _joy_radius := 90.0
var _joy_layer: Control
var _talk_button: Button
var _restart_button: Button
var _fullscreen_button: Button
var _fullscreen_check := 0.0


func _ready() -> void:
	# Marcador de build visivel: confirma na tela que o navegador
	# carregou a versao nova (equipe viva + mundo sincronizado).
	title.text = "TABLE FORGE - casinha habitável"
	dialog.visible = false
	prompt.visible = false
	fps_label.text = "FPS: 0"
	_touch_mode = _detect_touch()
	_build_touch_controls()
	get_tree().get_root().connect("size_changed", self, "_layout")
	_layout()


func _detect_touch() -> bool:
	# PC NUNCA mostra comandos de celular. A regra antiga aceitava
	# apenas "(pointer: coarse) + maxTouchPoints"; alguns PCs/navegadores
	# com tela touch reportam isso e ligavam joystick/FALAR/REINICIAR.
	# Agora desktop conhecido (Windows, ChromeOS, Linux X11 e Mac sem
	# toque de iPad) e excluido antes de qualquer teste de ponteiro.
	# Celular/tablet entra pelo user-agent mobile, userAgentData.mobile
	# ou iPad em modo desktop; o fallback por ponteiro exige dedo como
	# ponteiro primario, sem mouse/trackpad fino e sem hover.
	if Engine.has_singleton("JavaScript"):
		var js = Engine.get_singleton("JavaScript")
		if js != null:
			var result = js.eval("""(function(){var ua=navigator.userAgent||'';var touch=navigator.maxTouchPoints||0;var mobileUA=/Android|iPhone|iPad|iPod|Mobile|Windows Phone/i.test(ua);var mobileData=!!(navigator.userAgentData&&navigator.userAgentData.mobile===true);var iPadDesktop=/Macintosh/i.test(ua)&&touch>1;if(mobileUA||mobileData||iPadDesktop)return 1;var desktopUA=/Windows NT|CrOS|X11;.*Linux|Macintosh/i.test(ua);if(desktopUA)return 0;if(!window.matchMedia)return 0;var coarse=window.matchMedia('(pointer: coarse)').matches;var fine=window.matchMedia('(pointer: fine)').matches;var hover=window.matchMedia('(hover: hover)').matches;return coarse&&touch>0&&!fine&&!hover?1:0;})()""")
			return result == 1
	var os_name := OS.get_name()
	return os_name == "Android" or os_name == "iOS"


func _build_touch_controls() -> void:
	# Camada que desenha o joystick; nao bloqueia botoes nem o jogo.
	_joy_layer = Control.new()
	_joy_layer.name = "TouchJoystick"
	_joy_layer.anchor_right = 1.0
	_joy_layer.anchor_bottom = 1.0
	_joy_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_joy_layer)
	_joy_layer.connect("draw", self, "_draw_joystick")

	_talk_button = _make_touch_button("FALAR", Color(0.0, 0.9, 0.4, 0.85))
	_talk_button.connect("button_down", self, "_on_talk_down")
	root.add_child(_talk_button)

	_restart_button = _make_touch_button("REINICIAR", Color(0.54, 0.17, 0.89, 0.85))
	_restart_button.connect("button_down", self, "_on_restart_down")
	root.add_child(_restart_button)

	# So no celular: expandir tela cheia / voltar pra tela normal.
	_fullscreen_button = _make_touch_button("TELA CHEIA", Color(1.0, 0.72, 0.12, 0.9))
	_fullscreen_button.connect("button_down", self, "_on_fullscreen_down")
	root.add_child(_fullscreen_button)
	_update_fullscreen_label()


func _make_touch_button(text: String, accent: Color) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.06, 0.05, 0.09, 0.82)
	normal.border_width_left = 3
	normal.border_width_top = 3
	normal.border_width_right = 3
	normal.border_width_bottom = 3
	normal.border_color = accent
	normal.corner_radius_top_left = 28
	normal.corner_radius_top_right = 28
	normal.corner_radius_bottom_right = 28
	normal.corner_radius_bottom_left = 28
	normal.corner_detail = 8
	var pressed := normal.duplicate()
	pressed.bg_color = accent
	b.add_stylebox_override("normal", normal)
	b.add_stylebox_override("hover", normal)
	b.add_stylebox_override("pressed", pressed)
	b.add_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_color_override("font_color", Color(0.96, 0.97, 0.92))
	b.add_color_override("font_color_pressed", Color(0.04, 0.05, 0.07))
	b.add_color_override("font_color_hover", Color(0.96, 0.97, 0.92))
	return b


func _layout() -> void:
	var vp := get_viewport().get_visible_rect().size
	var portrait := vp.y > vp.x
	var unit: float = min(vp.x, vp.y)

	# Touch e definido pelo aparelho (_detect_touch), nunca pelo
	# tamanho da janela: redimensionar/rotacionar nao liga touch no PC
	# nem desliga no celular (que joga na horizontal).

	# Titulo nunca invade o FPS; dica encurta em tela estreita/retrato.
	title.margin_right = max(220.0, vp.x - 170.0)
	if _touch_mode and portrait:
		hint.text = "Joystick andar  |  FALAR/entrar  |  REINICIAR"
	elif _touch_mode:
		hint.text = "Joystick: andar  |  FALAR: falar/entrar na casa  |  REINICIAR: quest"
	elif portrait:
		hint.text = "WASD/setas: andar  |  E: falar/entrar  |  R: reiniciar"
	else:
		hint.text = "WASD/setas: andar  |  E: falar/entrar na casa  |  R: reiniciar quest"

	# Prompt e dialogo cabem em qualquer largura, acima dos controles.
	var prompt_w: float = min(480.0, vp.x - 24.0)
	prompt.margin_left = -prompt_w * 0.5
	prompt.margin_right = prompt_w * 0.5
	if _prompt_action != "":
		prompt.text = ("Toque em FALAR para " if _touch_mode else "Pressione E para ") + _prompt_action
	else:
		prompt.text = "Toque em FALAR para falar com o NPC" if _touch_mode else "Pressione E para falar com o NPC"
	var dialog_w: float = min(640.0, vp.x - 24.0)
	var dialog_h: float = clamp(vp.y * 0.20, 118.0, 170.0)
	var dialog_bottom := -150.0 if _touch_mode else -58.0
	dialog.margin_left = -dialog_w * 0.5
	dialog.margin_right = dialog_w * 0.5
	dialog.margin_top = dialog_bottom - dialog_h
	dialog.margin_bottom = dialog_bottom
	dialog.rect_pivot_offset = Vector2(dialog_w * 0.5, dialog_h * 0.5)

	# Joystick e botoes proporcionais a menor dimensao: alvo de toque
	# grande no celular, sem cobrir a tela no desktop/tablet.
	_joy_radius = clamp(unit * 0.16, 72.0, 120.0)
	_joy_center = Vector2(_joy_radius + 36.0, vp.y - _joy_radius - 64.0)
	if _joy_touch_id == -1:
		_joy_knob = _joy_center
	var btn_w: float = clamp(unit * 0.30, 132.0, 190.0)
	var btn_h: float = clamp(unit * 0.13, 64.0, 92.0)
	_talk_button.rect_position = Vector2(vp.x - btn_w - 28.0, vp.y - btn_h * 2.0 - 84.0)
	_talk_button.rect_size = Vector2(btn_w, btn_h)
	_restart_button.rect_position = Vector2(vp.x - btn_w - 28.0, vp.y - btn_h - 64.0)
	_restart_button.rect_size = Vector2(btn_w, btn_h)
	var fs_w: float = clamp(unit * 0.34, 150.0, 220.0)
	var fs_h: float = clamp(unit * 0.11, 52.0, 72.0)
	_fullscreen_button.rect_position = Vector2((vp.x - fs_w) * 0.5, 54.0)
	_fullscreen_button.rect_size = Vector2(fs_w, fs_h)

	var show := _touch_mode
	_joy_layer.visible = show
	_talk_button.visible = show
	_restart_button.visible = show
	_fullscreen_button.visible = show
	if _joy_layer != null:
		_joy_layer.update()


func _draw_joystick() -> void:
	if not _touch_mode:
		return
	_joy_layer.draw_circle(_joy_center, _joy_radius, Color(0.06, 0.05, 0.09, 0.45))
	_joy_layer.draw_arc(_joy_center, _joy_radius, 0.0, TAU, 48, Color(0.0, 1.0, 0.4, 0.75), 4.0, true)
	_joy_layer.draw_circle(_joy_knob, _joy_radius * 0.42, Color(0.0, 0.9, 0.4, 0.85))
	_joy_layer.draw_arc(_joy_knob, _joy_radius * 0.42, 0.0, TAU, 40, Color(0.05, 0.04, 0.09, 0.9), 3.0, true)


func _input(event: InputEvent) -> void:
	if not _touch_mode:
		# PC: nenhum comando de celular, nem por clique/toque emulado.
		return
	if event is InputEventScreenTouch:
		if event.pressed and _joy_touch_id == -1 and _is_joystick_area(event.position):
			_joy_touch_id = event.index
			_update_joystick(event.position)
		elif not event.pressed and event.index == _joy_touch_id:
			_release_joystick()
	elif event is InputEventScreenDrag:
		if event.index == _joy_touch_id:
			_update_joystick(event.position)
	elif event is InputEventMouseButton and event.button_index == BUTTON_LEFT:
		# So no mobile: toque emulado como mouse move o joystick.
		if event.pressed and _is_joystick_area(event.position):
			_joy_mouse = true
			_update_joystick(event.position)
		elif not event.pressed and _joy_mouse:
			_joy_mouse = false
			_release_joystick()
	elif event is InputEventMouseMotion and _joy_mouse:
		_update_joystick(event.position)


func _is_joystick_area(pos: Vector2) -> bool:
	var vp := get_viewport().get_visible_rect().size
	# Metade esquerda e metade inferior: nao rouba toque dos botoes/dialogo.
	return pos.x < vp.x * 0.5 and pos.y > vp.y * 0.42


func _update_joystick(pos: Vector2) -> void:
	var offset := pos - _joy_center
	if offset.length() > _joy_radius:
		offset = offset.normalized() * _joy_radius
	_joy_knob = _joy_center + offset
	_move_vector = offset / _joy_radius
	if _move_vector.length() < 0.14:
		_move_vector = Vector2.ZERO
	_joy_layer.update()


func _release_joystick() -> void:
	_joy_touch_id = -1
	_move_vector = Vector2.ZERO
	_joy_knob = _joy_center
	_joy_layer.update()


func get_move_vector() -> Vector2:
	return _move_vector


func is_touch_mode() -> bool:
	return _touch_mode


func _on_talk_down() -> void:
	emit_signal("interact_pressed")


func _on_restart_down() -> void:
	emit_signal("restart_pressed")


func _is_fullscreen() -> bool:
	if Engine.has_singleton("JavaScript"):
		var js = Engine.get_singleton("JavaScript")
		if js != null:
			return js.eval("document.fullscreenElement?1:0") == 1
	return OS.window_fullscreen


func _update_fullscreen_label() -> void:
	if _fullscreen_button != null:
		_fullscreen_button.text = "SAIR TELA CHEIA" if _is_fullscreen() else "TELA CHEIA"


func _on_fullscreen_down() -> void:
	if Engine.has_singleton("JavaScript"):
		var js = Engine.get_singleton("JavaScript")
		if js != null:
			# Expandir trava horizontal; desexpandir volta tela normal
			# e destrava orientacao. iPhone/Safari sem fullscreen de
			# elemento: chamada falha em silencio, rotulo nao muda.
			js.eval("""(function(){try{if(document.fullscreenElement){var p=document.exitFullscreen?document.exitFullscreen():null;Promise.resolve(p).then(function(){if(screen.orientation&&screen.orientation.unlock)screen.orientation.unlock();}).catch(function(){});}else{var el=document.documentElement;var pr=el.requestFullscreen?el.requestFullscreen():null;Promise.resolve(pr).then(function(){if(screen.orientation&&screen.orientation.lock)screen.orientation.lock('landscape').catch(function(){});}).catch(function(){});}}catch(e){}})()""")
	else:
		OS.window_fullscreen = not OS.window_fullscreen
	_update_fullscreen_label()


func _process(delta: float) -> void:
	fps_label.text = "FPS: %d" % Engine.get_frames_per_second()
	if _touch_mode:
		_fullscreen_check -= delta
		if _fullscreen_check <= 0.0:
			_fullscreen_check = 0.5
			_update_fullscreen_label()
	if dialog.visible:
		_dialog_time_left -= delta
		if _dialog_time_left <= 0.0:
			hide_dialog()


func show_dialog(text: String, seconds := 5.0) -> void:
	dialog_text.text = text
	_dialog_time_left = seconds
	dialog.visible = true
	prompt.visible = false
	dialog_tween.stop_all()
	dialog.modulate = Color(1, 1, 1, 0)
	dialog.rect_scale = Vector2(0.92, 0.92)
	dialog_tween.interpolate_property(dialog, "modulate", Color(1, 1, 1, 0), Color(1, 1, 1, 1), 0.16, Tween.TRANS_QUAD, Tween.EASE_OUT)
	dialog_tween.interpolate_property(dialog, "rect_scale", Vector2(0.92, 0.92), Vector2.ONE, 0.20, Tween.TRANS_BACK, Tween.EASE_OUT)
	dialog_tween.start()


func hide_dialog() -> void:
	dialog.visible = false
	_dialog_time_left = 0.0


func is_dialog_visible() -> bool:
	return dialog.visible


func set_prompt_visible(value: bool) -> void:
	prompt.visible = value and not dialog.visible


func set_prompt_text(action: String) -> void:
	# Acao contextual do prompt (porta da casinha). Vazio volta ao NPC.
	if action == _prompt_action:
		return
	_prompt_action = action
	_layout()
