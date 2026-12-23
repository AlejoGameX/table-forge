extends KinematicBody

# Jogador Caleu: KinematicBody + modelo 3D low-poly articulado.
# Controles: WASD + setas. E e tratado pelo main.gd (interacao com NPC).
# O Sprite3D antigo fica oculto (fallback), a sombra continua.

const SF = preload("res://scripts/sprite_factory.gd")
const C3D = preload("res://scripts/character_3d.gd")

export var speed := 5.0
export var dust_enabled := true
export var bob_amount := 0.05

onready var sprite: Sprite3D = $Sprite
onready var shadow: Sprite3D = $Shadow
onready var dust: CPUParticles = $Dust

var _model: Dictionary
var _walking := false
var _walk_phase := 0.0
var _time := 0.0
var _tween: Tween
var _hud = null


func _ready() -> void:
	sprite.visible = false
	shadow.texture = SF.make_shadow()
	dust.mesh = SF.make_particle_mesh(0.16, Color(0.72, 0.66, 0.54, 0.7), false)
	dust.emitting = false
	_model = C3D.build("caleu")
	add_child(_model["root"])
	_tween = Tween.new()
	_tween.name = "SquashTween"
	add_child(_tween)
	_hud = get_parent().get_node_or_null("HUD")


func _physics_process(delta: float) -> void:
	_time += delta
	var dir := Vector3.ZERO
	dir.x = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	dir.z = Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	if Input.is_key_pressed(KEY_D):
		dir.x += 1.0
	if Input.is_key_pressed(KEY_A):
		dir.x -= 1.0
	if Input.is_key_pressed(KEY_S):
		dir.z += 1.0
	if Input.is_key_pressed(KEY_W):
		dir.z -= 1.0
	if _hud != null and _hud.has_method("get_move_vector"):
		var touch_dir: Vector2 = _hud.get_move_vector()
		dir.x += touch_dir.x
		dir.z += touch_dir.y
	dir.x = clamp(dir.x, -1.0, 1.0)
	dir.z = clamp(dir.z, -1.0, 1.0)
	if dir.length() > 1.0:
		dir = dir.normalized()

	var moving := dir.length() > 0.05
	if moving != _walking:
		_walking = moving
		_on_walk_changed(moving)

	move_and_slide(dir * speed, Vector3.UP)

	var root: Spatial = _model["root"]
	var body: Spatial = _model["body"]
	if moving:
		# Gira o modelo pra direcao do movimento (frente local = +Z)
		var target_y := atan2(dir.x, dir.z)
		root.rotation.y = lerp_angle(root.rotation.y, target_y, min(1.0, delta * 12.0))
		_walk_phase += delta * 11.0
		var swing := sin(_walk_phase) * 0.65
		_model["leg_l"].rotation.x = swing
		_model["leg_r"].rotation.x = -swing
		_model["arm_l"].rotation.x = -swing * 0.85
		_model["arm_r"].rotation.x = swing * 0.85
		body.translation.y = abs(sin(_walk_phase)) * bob_amount
		body.rotation.z = sin(_walk_phase) * 0.05
	else:
		_walk_phase = 0.0
		for key in ["leg_l", "leg_r", "arm_l", "arm_r"]:
			_model[key].rotation.x = lerp(_model[key].rotation.x, 0.0, min(1.0, delta * 10.0))
		# Respiracao idle
		body.translation.y = sin(_time * 2.4) * 0.015
		body.rotation.z = 0.0
		_model["arm_l"].rotation.z = 0.06 + sin(_time * 2.4) * 0.03
		_model["arm_r"].rotation.z = -0.06 - sin(_time * 2.4) * 0.03

	dust.emitting = _walking and dust_enabled


func _on_walk_changed(walking: bool) -> void:
	if walking:
		_squash(Vector3(1.12, 0.88, 1.12), 0.18)
	else:
		_squash(Vector3(0.92, 1.08, 0.92), 0.20)


func play_interact() -> void:
	_squash(Vector3(1.22, 0.78, 1.22), 0.30)


func _squash(target: Vector3, duration: float) -> void:
	if _tween == null:
		return
	var root: Spatial = _model["root"]
	_tween.stop_all()
	root.scale = Vector3.ONE * 1.12
	_tween.interpolate_property(root, "scale", Vector3.ONE * 1.12, target * 1.12, duration * 0.5, Tween.TRANS_QUAD, Tween.EASE_OUT)
	_tween.interpolate_property(root, "scale", target * 1.12, Vector3.ONE * 1.12, duration * 0.5, Tween.TRANS_ELASTIC, Tween.EASE_OUT, duration * 0.5)
	_tween.start()
