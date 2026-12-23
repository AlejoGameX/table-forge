extends Spatial

# Câmera 3/4: segue o alvo com lerp e aplica screen shake com decaimento.
# A Camera filha já está com rotação X = -45° e FOV 50 na cena.

export var target_path: NodePath
export var follow_speed := 5.0
export var shake_decay := 1.6
export var shake_strength := 0.38

onready var camera: Camera = $Camera

var _target: Spatial
var _trauma := 0.0
var _noise := OpenSimplexNoise.new()
var _noise_y := OpenSimplexNoise.new()
var _time := 0.0


func _ready() -> void:
	_noise.seed = 1337
	_noise.period = 32.0
	_noise.octaves = 2
	_noise_y.seed = 4242
	_noise_y.period = 32.0
	_noise_y.octaves = 2

	_target = get_node_or_null( target_path )
	if _target != null:
		snap_to( _target.global_transform.origin )


func _process( delta: float ) -> void:
	_time += delta

	if _target != null and is_instance_valid( _target ):
		var wanted := Vector3( _target.global_transform.origin.x, global_transform.origin.y, _target.global_transform.origin.z )
		var weight := 1.0 - exp( -follow_speed * delta )
		global_transform.origin = global_transform.origin.linear_interpolate( wanted, weight )

	_trauma = max( 0.0, _trauma - shake_decay * delta )
	var amount := _trauma * _trauma
	camera.h_offset = _noise.get_noise_2d( _time * 22.0, 0.0 ) * shake_strength * amount
	camera.v_offset = _noise_y.get_noise_2d( 0.0, _time * 22.0 ) * shake_strength * amount


func snap_to( world_position: Vector3 ) -> void:
	global_transform.origin = Vector3( world_position.x, global_transform.origin.y, world_position.z )
	camera.h_offset = 0.0
	camera.v_offset = 0.0


func add_trauma( amount: float ) -> void:
	_trauma = clamp( _trauma + amount, 0.0, 1.0 )
