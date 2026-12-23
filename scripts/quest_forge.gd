extends Spatial

# Passo 2 - Quest dos Cristais da Forja.
# Identidade definitiva TABLE FORGE: chibi, contorno cartoon e quadrados
# arredondados tambem nos cristais e na mesa da forja. Assets nativos.
# R reinicia a cena. Nao altera os scripts do Passo 1.

var _crystals := []
var _collected := 0
var _total := 3
var _time := 0.0
var _r_was_down := false
var _objective_label: Label
var _objective_panel: Panel
var _world = null
var _pending := {}

const ST = preload("res://scripts/character_3d.gd")

onready var player = get_parent().get_node("Player")
onready var npc = get_parent().get_node("NPC")
onready var hud = get_parent().get_node("HUD")
onready var camera_rig = get_parent().get_node("CameraRig")


func _ready() -> void:
	_spawn_forge_table(Vector3(0, 0, -8))
	_spawn_crystal(Vector3(-8, 1.0, -3), Color(0.0, 1.0, 0.4))
	_spawn_crystal(Vector3(8.5, 1.0, 2), Color(0.54, 0.17, 0.89))
	_spawn_crystal(Vector3(0, 1.0, -12), Color(1.0, 0.78, 0.2))
	_make_objective_hud()
	_update_objective()


func _process(delta: float) -> void:
	_time += delta
	var p: Vector3 = player.global_transform.origin
	for c in _crystals:
		if not c.visible:
			continue
		c.rotate_y(delta * 2.2)
		c.translation.y = 1.0 + sin(_time * 2.4 + c.translation.x) * 0.18
		var flat := Vector2(p.x - c.translation.x, p.z - c.translation.z)
		if flat.length() <= 1.4:
			_collect(c)

	var r_down := Input.is_key_pressed(KEY_R)
	if r_down and not _r_was_down:
		request_reset()
	_r_was_down = r_down


func bind_world(world) -> void:
	_world = world
	world.connect("snapshot", self, "_on_snapshot")
	world.connect("crystals_changed", self, "_on_crystals")
	world.connect("world_reset", self, "_on_world_reset")


func _on_snapshot(data: Dictionary) -> void:
	_apply_crystals(data.get("crystals", []), false)


func _on_crystals(state: Array, _by: String) -> void:
	_apply_crystals(state, true)


func _on_world_reset(_by: String) -> void:
	_pending.clear()
	for c in _crystals:
		c.visible = true
	_collected = 0
	_update_objective()
	hud.show_dialog("Mundo reiniciado: os Cristais da Forja voltaram para todo mundo.", 3.0)


func request_reset() -> void:
	if _world != null and _world.online:
		_world.reset_world()
	else:
		get_tree().reload_current_scene()


func _apply_crystals(state: Array, announce: bool) -> void:
	_pending.clear()
	var before := _collected
	_collected = 0
	for i in range(min(state.size(), _crystals.size())):
		_crystals[i].visible = not (state[i] == true)
		if state[i] == true:
			_collected += 1
	_update_objective()
	if announce and _collected > before:
		_on_collected_feedback()


func _collect(crystal: Spatial) -> void:
	var idx := _crystals.find(crystal)
	if _world != null and _world.online:
		if _pending.has(idx):
			return
		_pending[idx] = true
		_world.collect(idx)
		return
	crystal.visible = false
	_collected += 1
	_update_objective()
	_on_collected_feedback()


func _on_collected_feedback() -> void:
	player.play_interact()
	camera_rig.add_trauma(0.25)
	if _collected >= _total:
		npc.celebrate()
		hud.show_dialog("Heart Fliper: os 3 Cristais da Forja sao teus, Caleu. A mesa acendeu. Passo 2 completo! Usa REINICIAR ou R para jogar de novo.", 7.0)
	else:
		hud.show_dialog("Cristal da Forja %d/%d coletado. Faltam %d." % [_collected, _total, _total - _collected], 3.0)


func _update_objective() -> void:
	if _objective_label != null:
		var suffix := "  (REINICIAR)" if hud != null and hud.has_method("is_touch_mode") and hud.is_touch_mode() else "   (R = reiniciar)"
		_objective_label.text = "Quest: Cristais da Forja  %d/%d%s" % [_collected, _total, suffix]


func _make_objective_hud() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	var panel := Panel.new()
	_objective_panel = panel
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.05, 0.09, 0.94)
	style.border_width_left = 3
	style.border_width_top = 3
	style.border_width_right = 3
	style.border_width_bottom = 3
	style.border_color = Color(0.05, 0.04, 0.09, 1)
	style.corner_radius_top_left = 16
	style.corner_radius_top_right = 16
	style.corner_radius_bottom_right = 16
	style.corner_radius_bottom_left = 16
	style.corner_detail = 8
	panel.add_stylebox_override("panel", style)
	layer.add_child(panel)
	_objective_label = Label.new()
	_objective_label.clip_text = true
	_objective_label.add_color_override("font_color", Color(0.85, 1.0, 0.9))
	layer.add_child(_objective_label)
	get_tree().get_root().connect("size_changed", self, "_layout_objective")
	_layout_objective()


func _spawn_crystal(pos: Vector3, color: Color) -> void:
	# Cristal chibi: prisma gordinho contornado, filhotes ao lado,
	# base de pedra quadrada arredondada e brilhinhos redondos.
	var root := Spatial.new()
	root.translation = pos
	add_child(root)
	ST._prism(root, Vector3(0, 0.15, 0), Vector3(0.85, 1.55, 0.85), color, Vector3(0, 45, 0), 0.9, 0.055)
	ST._prism(root, Vector3(-0.52, -0.28, 0.18), Vector3(0.42, 0.8, 0.42), color.lightened(0.18), Vector3(0, 20, -14), 0.8, 0.04)
	ST._prism(root, Vector3(0.52, -0.34, -0.12), Vector3(0.38, 0.68, 0.38), color.darkened(0.12), Vector3(0, 60, 14), 0.8, 0.04)
	ST._rbox(root, Vector3(0, -0.82, 0), Vector3(1.35, 0.34, 1.35), Color(0.55, 0.54, 0.56), Vector3(0, 45, 0), 0.0, 0.85, 0.05)
	ST._sphere(root, Vector3(-0.65, 0.75, 0.3), 0.11, Color(1, 1, 1), Vector3.ONE, 1.0, 0.025)
	ST._sphere(root, Vector3(0.62, 0.45, -0.25), 0.09, Color(1, 1, 1), Vector3.ONE, 1.0, 0.025)
	_crystals.append(root)


func _spawn_forge_table(pos: Vector3) -> void:
	# Mesa da forja chibi: base gordinha quadrada arredondada, tampo
	# enorme, bigorna, chamine, nucleo emissivo e ferramentas, tudo
	# com contorno cartoon. Colisao igual a de antes.
	var body := StaticBody.new()
	body.translation = pos
	add_child(body)
	ST._rbox(body, Vector3(0, 0.42, 0), Vector3(2.7, 0.85, 1.5), Color(0.30, 0.24, 0.42), Vector3.ZERO, 0.0, 0.65, 0.06)
	ST._rbox(body, Vector3(0, 0.98, 0), Vector3(3.15, 0.34, 1.85), Color(0.55, 0.35, 0.19), Vector3.ZERO, 0.0, 0.85, 0.06)
	for sx in [-1.25, 1.25]:
		ST._rbox(body, Vector3(sx, 0.35, 0.62), Vector3(0.42, 0.72, 0.42), Color(0.36, 0.22, 0.12), Vector3.ZERO, 0.0, 0.85, 0.045)
	# Fornalha com boca emissiva na frente.
	ST._rbox(body, Vector3(-0.85, 1.5, -0.25), Vector3(1.25, 0.95, 1.05), Color(0.42, 0.38, 0.46), Vector3.ZERO, 0.0, 0.65, 0.055)
	ST._rbox(body, Vector3(-0.85, 1.42, 0.34), Vector3(0.72, 0.55, 0.18), Color(1.0, 0.55, 0.15), Vector3.ZERO, 1.1, 0.85, 0.04)
	ST._cone(body, Vector3(-0.85, 2.35, -0.35), 0.26, 0.36, 0.85, Color(0.30, 0.27, 0.36), Vector3.ZERO, 0.0, 0.045)
	ST._sphere(body, Vector3(-0.85, 2.95, -0.35), 0.26, Color(0.97, 0.97, 1.0), Vector3.ONE, 0.0, 0.04)
	# Bigorna gordinha e martelo.
	ST._rbox(body, Vector3(0.75, 1.32, 0.25), Vector3(0.95, 0.38, 0.55), Color(0.62, 0.64, 0.70), Vector3.ZERO, 0.0, 0.8, 0.05)
	ST._rbox(body, Vector3(0.75, 1.62, 0.25), Vector3(1.25, 0.3, 0.62), Color(0.78, 0.80, 0.86), Vector3.ZERO, 0.0, 0.85, 0.05)
	ST._rbox(body, Vector3(0.35, 1.72, 0.62), Vector3(0.16, 0.16, 0.85), Color(0.55, 0.35, 0.19), Vector3(18, 24, 0), 0.0, 0.9, 0.03)
	ST._rbox(body, Vector3(0.08, 1.86, 0.92), Vector3(0.5, 0.34, 0.34), Color(0.45, 0.47, 0.54), Vector3(0, 24, 0), 0.0, 0.8, 0.04)
	# Nucleo cristal da forja sobre suporte dourado.
	ST._rbox(body, Vector3(0.05, 1.3, -0.45), Vector3(0.62, 0.3, 0.62), Color(1.0, 0.78, 0.20), Vector3(0, 45, 0), 0.25, 0.85, 0.045)
	ST._prism(body, Vector3(0.05, 1.95, -0.45), Vector3(0.58, 0.95, 0.58), Color(0.0, 1.0, 0.4), Vector3(0, 45, 0), 1.2, 0.05)
	ST.merge_static(body)
	var shape := CollisionShape.new()
	var box := BoxShape.new()
	box.extents = Vector3(1.5, 0.7, 0.85)
	shape.shape = box
	shape.translation = Vector3(0, 0.7, 0)
	body.add_child(shape)


func _layout_objective() -> void:
	if _objective_panel == null or _objective_label == null:
		return
	var vp := get_viewport().get_visible_rect().size
	var w: float = min(430.0, vp.x - 28.0)
	_objective_panel.rect_position = Vector2(14, 48)
	_objective_panel.rect_size = Vector2(w, 36)
	_objective_label.rect_position = Vector2(24, 55)
	_objective_label.rect_size = Vector2(w - 20.0, 24)
