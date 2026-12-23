extends StaticBody

# NPC Heart Fliper: patrulha entre 2 pontos, modelo 3D low-poly articulado,
# brilho e squash ao interagir. Sprite3D antigo fica oculto (fallback).

const SF = preload("res://scripts/sprite_factory.gd")
const C3D = preload("res://scripts/character_3d.gd")

export var patrol_offset_a := Vector3(-1.8, 0, 0)
export var patrol_offset_b := Vector3(1.8, 0, 0)
export var move_speed := 1.2
export var idle_pause := 0.9
export var bob_amount := 0.04
export var talk_radius := 3.2

onready var sprite: Sprite3D = $Sprite
onready var shadow: Sprite3D = $Shadow
onready var sparkles: CPUParticles = $Sparkles

var _model: Dictionary
var _point_a := Vector3.ZERO
var _point_b := Vector3.ZERO
var _target := Vector3.ZERO
var _pause := 0.0
var _time := 0.0
var _walk_phase := 0.0
var _tween: Tween


func _ready() -> void:
	sprite.visible = false
	shadow.texture = SF.make_shadow()
	sparkles.mesh = SF.make_particle_mesh(0.22, Color(1.0, 0.86, 0.42, 1.0), true)
	_model = C3D.build("heart")
	add_child(_model["root"])
	_point_a = global_transform.origin + patrol_offset_a
	_point_b = global_transform.origin + patrol_offset_b
	_target = _point_b
	_tween = Tween.new()
	_tween.name = "NpcTween"
	add_child(_tween)


func _physics_process(delta: float) -> void:
	_time += delta
	var walking := false
	var move_dir := Vector3.ZERO
	if _pause > 0.0:
		_pause -= delta
	else:
		var to_target := _target - global_transform.origin
		to_target.y = 0.0
		if to_target.length() < 0.06:
			if _target.distance_to(_point_a) < 0.1:
				_target = _point_b
			else:
				_target = _point_a
			_pause = idle_pause
		else:
			walking = true
			move_dir = to_target.normalized()
			var step := min(move_speed * delta, to_target.length())
			global_transform.origin += move_dir * step

	var root: Spatial = _model["root"]
	var body: Spatial = _model["body"]
	if walking:
		var target_y := atan2(move_dir.x, move_dir.z)
		root.rotation.y = lerp_angle(root.rotation.y, target_y, min(1.0, delta * 8.0))
		_walk_phase += delta * 9.0
		var swing := sin(_walk_phase) * 0.55
		_model["leg_l"].rotation.x = swing
		_model["leg_r"].rotation.x = -swing
		_model["arm_l"].rotation.x = -swing * 0.8
		_model["arm_r"].rotation.x = swing * 0.8
		body.translation.y = abs(sin(_walk_phase)) * bob_amount
	else:
		# Idle: encara a camera (+Z), respira e acena de leve
		root.rotation.y = lerp_angle(root.rotation.y, 0.0, min(1.0, delta * 5.0))
		for key in ["leg_l", "leg_r", "arm_l"]:
			_model[key].rotation.x = lerp(_model[key].rotation.x, 0.0, min(1.0, delta * 8.0))
		_model["arm_r"].rotation.x = lerp(_model["arm_r"].rotation.x, -2.4, min(1.0, delta * 6.0))
		_model["arm_r"].rotation.z = sin(_time * 6.0) * 0.35
		body.translation.y = sin(_time * 2.6) * 0.02


func is_player_near(player_position: Vector3) -> bool:
	return global_transform.origin.distance_to(player_position) <= talk_radius


func celebrate() -> void:
	_pause = max(_pause, 1.0)
	sparkles.emitting = true
	if sparkles.has_method("restart"):
		sparkles.restart()
	if _tween != null:
		var root: Spatial = _model["root"]
		_tween.stop_all()
		root.scale = Vector3(1.18, 0.84, 1.18) * 1.12
		_tween.interpolate_property(root, "scale", Vector3(1.18, 0.84, 1.18) * 1.12, Vector3.ONE * 1.12, 0.6, Tween.TRANS_ELASTIC, Tween.EASE_OUT)
		_tween.start()
