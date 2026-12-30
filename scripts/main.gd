extends Spatial

# Passo 1 - Núcleo visual de TABLE FORGE.
# Liga o chão procedural, a interação com o NPC e o game juice.

const SF = preload( "res://scripts/sprite_factory.gd" )
const TeamNPCs = preload( "res://scripts/team_npcs.gd" )
const WorldSync = preload( "res://scripts/world_sync.gd" )
const C3D = preload( "res://scripts/character_3d.gd" )

export var npc_talk_distance := 3.2

onready var player = $Player
onready var npc = $NPC
onready var hud = $HUD
onready var camera_rig = $CameraRig

var _e_was_down := false
var team = null
var world = null
var _remotes := {}
var _send_acc := 0.0
var _npc_acc := 0.0
var _last_pos := Vector3.ZERO
var _remote_npcs := []
var _npcs_fresh_until := 0

# Casinhas habitaveis (30/12): porta da fachada (z=-8.6, na frente da
# casa) entra no interior em z=24; porta interna sai de volta. E no
# teclado ou botao FALAR no celular, mesmo gesto de interagir.
const HOUSES := [
	{"name": "casinha verde", "door": Vector3(-6.5, 0, -8.6),
		"inside": Vector3(-6.5, 0, 26.4), "exit_door": Vector3(-6.5, 0, 27.2),
		"outside": Vector3(-6.5, 0, -7.3)},
	{"name": "casinha roxa", "door": Vector3(7, 0, -8.6),
		"inside": Vector3(7, 0, 26.4), "exit_door": Vector3(7, 0, 27.2),
		"outside": Vector3(7, 0, -7.3)},
]
var _door_house: Dictionary = {}
var _door_entering := true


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
	# Mesmo mundo no PC e no celular: sala compartilhada em tempo real.
	world = WorldSync.new()
	world.name = "WorldSync"
	var touch: bool = hud.has_method("is_touch_mode") and hud.is_touch_mode()
	world.setup( player.global_transform.origin, touch )
	add_child( world )
	world.connect("snapshot", self, "_on_world_snapshot")
	world.connect("player_joined", self, "_on_player_joined")
	world.connect("player_left", self, "_on_player_left")
	world.connect("player_moved", self, "_on_player_moved")
	world.connect("npcs_received", self, "_on_npcs_received")
	world.connect("talk_received", self, "_on_talk_received")
	var quest = get_node_or_null("QuestForge")
	if quest != null and quest.has_method("bind_world"):
		quest.bind_world( world )
	_build_interior_collision()
	_last_pos = player.global_transform.origin
	camera_rig.snap_to( player.global_transform.origin )
	hud.set_prompt_visible( false )
	hud.hide_dialog()


func _process( delta: float ) -> void:
	if team != null:
		team.set_player_position( player.global_transform.origin )
	_sync_world( delta )
	var near := _is_player_near_npc()
	_update_door()
	if not _door_house.empty():
		# Porta manda no prompt: entrar/sair vem antes de falar.
		var verb := "entrar na" if _door_entering else "sair da"
		if hud.has_method("set_prompt_text"):
			hud.set_prompt_text( verb + " " + String(_door_house["name"]) )
		hud.set_prompt_visible( true )
	else:
		if hud.has_method("set_prompt_text"):
			hud.set_prompt_text( "" )
		hud.set_prompt_visible( near )

	if not near and _door_house.empty() and hud.is_dialog_visible():
		hud.hide_dialog()

	# E com detecção de borda (sem depender de InputMap extra)
	var e_down := Input.is_key_pressed( KEY_E )
	if e_down and not _e_was_down:
		_interact( near )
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
		if world != null:
			world.talk( String(member["spec"]["name"]) )
	else:
		hud.show_dialog( "Olá, Caleu! A forja te espera. — Heart Fliper", 5.0 )
		npc.celebrate()
	camera_rig.add_trauma( 0.6 )
	player.play_interact()


func _on_touch_interact() -> void:
	_interact( _is_player_near_npc() )


# --- Casinhas habitaveis: porta, interior e saida ---

func _update_door() -> void:
	_door_house = {}
	var a: Vector3 = player.global_transform.origin
	for house in HOUSES:
		var door: Vector3 = house["door"]
		if Vector2(a.x - door.x, a.z - door.z).length() <= 1.9:
			_door_house = house
			_door_entering = true
			return
		var exit_door: Vector3 = house["exit_door"]
		if Vector2(a.x - exit_door.x, a.z - exit_door.z).length() <= 1.9:
			_door_house = house
			_door_entering = false
			return


func _interact( near: bool ) -> void:
	if not _door_house.empty():
		_use_door()
	else:
		_try_talk( near )


func _use_door() -> void:
	var target: Vector3 = _door_house["inside"] if _door_entering else _door_house["outside"]
	player.translation = target
	_last_pos = target
	camera_rig.snap_to( target )
	player.play_interact()
	if _door_entering:
		hud.show_dialog( "Você entrou na " + String(_door_house["name"]) + "! Mesa, cama, estante e fogãozinho. Porta atrás de você pra sair.", 4.0 )
	else:
		hud.show_dialog( "Você saiu da " + String(_door_house["name"]) + ".", 2.5 )
	_door_house = {}


func _add_box_collision( pos: Vector3, extents: Vector3 ) -> void:
	var body := StaticBody.new()
	body.translation = pos
	var shape := CollisionShape.new()
	var box := BoxShape.new()
	box.extents = extents
	shape.shape = box
	body.add_child( shape )
	add_child( body )


func _build_interior_collision() -> void:
	# Paredes e moveis grandes dos dois interiores (centros em z=24).
	# Fica no main porque o merge_static do cenario apaga os filhos dele.
	for house in HOUSES:
		var cx: float = house["inside"].x
		var cz := 24.0
		_add_box_collision( Vector3(cx, 1.6, cz - 3.75), Vector3(4.7, 1.6, 0.3) )
		_add_box_collision( Vector3(cx, 0.8, cz + 3.75), Vector3(4.7, 0.8, 0.3) )
		_add_box_collision( Vector3(cx - 4.5, 1.6, cz), Vector3(0.3, 1.6, 3.75) )
		_add_box_collision( Vector3(cx + 4.5, 1.6, cz), Vector3(0.3, 1.6, 3.75) )
		# Mesa, cama, estante, fogao e bau.
		_add_box_collision( Vector3(cx + 0.6, 0.6, cz - 0.6), Vector3(1.25, 0.6, 0.75) )
		_add_box_collision( Vector3(cx - 3.15, 0.6, cz - 2.35), Vector3(1.05, 0.6, 1.25) )
		_add_box_collision( Vector3(cx + 4.05, 1.2, cz - 1.6), Vector3(0.35, 1.2, 1.2) )
		_add_box_collision( Vector3(cx + 3.55, 0.7, cz - 3.0), Vector3(0.7, 0.7, 0.6) )
		_add_box_collision( Vector3(cx + 3.75, 0.5, cz + 2.85), Vector3(0.7, 0.5, 0.5) )


func _on_touch_restart() -> void:
	var quest = get_node_or_null("QuestForge")
	if quest != null and quest.has_method("request_reset"):
		quest.request_reset()
	else:
		get_tree().reload_current_scene()


# --- Mundo compartilhado (PC + celular) ---

func _sync_world( delta: float ) -> void:
	# Jogadores remotos deslizam ate a ultima posicao recebida.
	for id in _remotes.keys():
		var r: Dictionary = _remotes[id]
		var holder: Spatial = r["holder"]
		holder.translation = holder.translation.linear_interpolate( r["target"], clamp(delta * 10.0, 0.0, 1.0) )
		var root: Spatial = r["root"]
		root.rotation.y = lerp_angle( root.rotation.y, float(r["ry"]), clamp(delta * 10.0, 0.0, 1.0) )
		root.translation.y = abs(sin(OS.get_ticks_msec() / 140.0)) * (0.07 if r["walking"] else 0.015)
	if world == null or not world.online:
		if team != null:
			team.set_following(false)
		return
	_send_acc += delta
	if _send_acc >= 0.1:
		_send_acc = 0.0
		var pos: Vector3 = player.global_transform.origin
		var walking := pos.distance_to( _last_pos ) > 0.02
		_last_pos = pos
		world.send_pos( pos, player.get_node("Model3D").rotation.y if player.has_node("Model3D") else 0.0, walking )
	# NPCs: o servidor transmite as posicoes da equipe, todos seguem igual.
	# Sem posicao fresca do servidor, a equipe vive local: nunca some.
	if team != null:
		team.set_following(OS.get_ticks_msec() < _npcs_fresh_until and not _remote_npcs.empty())
	if team != null and not _remote_npcs.empty() and OS.get_ticks_msec() < _npcs_fresh_until:
		for i in range(min(_remote_npcs.size(), team._members.size())):
			var m: Dictionary = team._members[i]
			var n: Array = _remote_npcs[i]
			if n.size() < 4:
				continue
			var target := Vector3(clamp(float(n[0]), -9.4, 9.4), 0, clamp(float(n[1]), -9.6, -1.2))
			m["holder"].translation = m["holder"].translation.linear_interpolate( target, clamp(delta * 8.0, 0.0, 1.0) )
			m["yaw"] = lerp_angle( float(m["yaw"]), float(n[2]), clamp(delta * 8.0, 0.0, 1.0) )
			m["moving"] = float(n[3]) > 0.5


func _on_world_snapshot( data: Dictionary ) -> void:
	for pl in data.get("players", []):
		if String(pl.get("id", "")) != world.my_id:
			_spawn_remote( pl )
	# Posicoes da equipe vem do servidor (snapshot + broadcast 5x/s).


func _on_player_joined( pl: Dictionary ) -> void:
	_spawn_remote( pl )
	hud.show_dialog( "Entrou no mundo: Caleu (%s). PC e celular no mesmo mapa!" % String(pl.get("device", "")), 3.0 )


func _on_player_left( id: String ) -> void:
	if _remotes.has(id):
		_remotes[id]["holder"].queue_free()
		_remotes.erase(id)


func _on_player_moved( data: Dictionary ) -> void:
	var id := String(data.get("id", ""))
	if not _remotes.has(id):
		return
	_remotes[id]["target"] = Vector3(float(data.get("x", 0)), 0, float(data.get("z", 8)))
	_remotes[id]["ry"] = float(data.get("ry", 0))
	_remotes[id]["walking"] = data.get("walking", false) == true


func _on_npcs_received( list: Array ) -> void:
	# Valida: lista da equipe com posicoes reais na praca. Lista zerada/
	# invalida (cliente de teste, host fantasma) nao arrasta ninguem pra
	# fora do mapa nem empilha a equipe atras da camera.
	if list.size() < 11:
		return
	var any_real := false
	for n in list:
		if typeof(n) != TYPE_ARRAY or n.size() < 4:
			return
		if abs(float(n[0])) > 0.01 or abs(float(n[1])) > 0.01:
			any_real = true
	if not any_real:
		return
	_remote_npcs = list
	_npcs_fresh_until = OS.get_ticks_msec() + 2500


func _on_talk_received( npc_name: String, _by: String ) -> void:
	if team != null:
		for m in team._members:
			if String(m["spec"]["name"]) == npc_name:
				team.celebrate( m )


func _spawn_remote( pl: Dictionary ) -> void:
	var id := String(pl.get("id", ""))
	if id == "" or id == world.my_id or _remotes.has(id):
		return
	var holder := Spatial.new()
	holder.name = "Remote_" + id
	holder.translation = Vector3(float(pl.get("x", 0)), 0, float(pl.get("z", 8)))
	add_child( holder )
	var model: Dictionary = C3D.build("caleu")
	var root: Spatial = model["root"]
	holder.add_child( root )
	var label := Label3D.new()
	label.text = "Caleu (%s)" % String(pl.get("device", "pc"))
	label.pixel_size = 0.007
	label.billboard = 1
	label.double_sided = true
	label.outline_modulate = Color(0.05, 0.04, 0.09)
	label.translation = Vector3(0, 2.5, 0)
	holder.add_child( label )
	_remotes[id] = {"holder": holder, "root": root, "target": holder.translation,
		"ry": float(pl.get("ry", 0)), "walking": false}
