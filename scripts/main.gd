extends Spatial

# Passo 1 - Núcleo visual de TABLE FORGE.
# Liga o chão procedural, a interação com o NPC e o game juice.

const SF = preload( "res://scripts/sprite_factory.gd" )
const TeamNPCs = preload( "res://scripts/team_npcs.gd" )

export var npc_talk_distance := 3.2

onready var player = $Player
onready var npc = $NPC
onready var hud = $HUD
onready var camera_rig = $CameraRig

var _e_was_down := false
var team = null


func _ready() -> void:
	# Chão com grama quadriculada (textura procedural tiled 15x)
	var ground_mesh := $Ground/Mesh as MeshInstance
	if ground_mesh != null:
		ground_mesh.material_override = SF.make_grass_material()

	if hud.has_signal("interact_pressed"):
		hud.connect("interact_pressed", self, "_on_touch_interact")
	if hud.has_signal("restart_pressed"):
		hud.connect("restart_pressed", self, "_on_touch_restart")
	# Equipe MAVEST no mapa: DnaK grande + 10 agentes pequenos (so NPC).
	team = TeamNPCs.new()
	team.name = "TeamNPCs"
	add_child( team )
	camera_rig.snap_to( player.global_transform.origin )
	hud.set_prompt_visible( false )
	hud.hide_dialog()


func _process( _delta: float ) -> void:
	if team != null:
		team.set_player_position( player.global_transform.origin )
	var near := _is_player_near_npc()
	hud.set_prompt_visible( near )

	if not near and hud.is_dialog_visible():
		hud.hide_dialog()

	# E com detecção de borda (sem depender de InputMap extra)
	var e_down := Input.is_key_pressed( KEY_E )
	if e_down and not _e_was_down:
		_try_talk( near )
	_e_was_down = e_down


func _is_player_near_npc() -> bool:
	return not _nearest_talker().empty()


# Quem esta perto pra conversar: Heart Fliper ou membro da equipe.
func _nearest_talker() -> Dictionary:
	var a: Vector3 = player.global_transform.origin
	var b: Vector3 = npc.global_transform.origin
	var heart_dist := Vector2( a.x - b.x, a.z - b.z ).length()
	var member: Dictionary = team.nearest( a, npc_talk_distance ) if team != null else {}
	if not member.empty():
		var p: Vector3 = member["holder"].global_transform.origin
		var member_dist := Vector2( a.x - p.x, a.z - p.z ).length()
		if member_dist <= heart_dist:
			return {"kind": "team", "member": member}
	if heart_dist <= npc_talk_distance:
		return {"kind": "heart"}
	return {}


func _try_talk( near: bool ) -> void:
	if not near:
		hud.hide_dialog()
		return

	if hud.is_dialog_visible():
		hud.hide_dialog()
		return

	var talker := _nearest_talker()
	if talker.get( "kind", "" ) == "team":
		var member: Dictionary = talker["member"]
		hud.show_dialog( member["spec"]["line"], 6.0 )
		team.celebrate( member )
	else:
		hud.show_dialog( "Olá, Caleu! A forja te espera. — Heart Fliper", 5.0 )
		npc.celebrate()
	camera_rig.add_trauma( 0.6 )
	player.play_interact()


func _on_touch_interact() -> void:
	_try_talk( _is_player_near_npc() )


func _on_touch_restart() -> void:
	get_tree().reload_current_scene()
