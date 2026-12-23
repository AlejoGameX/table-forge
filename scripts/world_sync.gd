extends Node

# Mundo compartilhado TABLE FORGE: PC e celular entram na MESMA sala
# (servidor table-forge-world, conta games). Presenca, cristais da quest
# e NPCs da equipe sincronizados em tempo real. Sem rede = solo (fallback).

signal snapshot(data)
signal player_joined(player)
signal player_left(id)
signal player_moved(data)
signal crystals_changed(state, by)
signal world_reset(by)
signal npcs_received(list)
signal host_changed(host_id)
signal online_changed(count)
signal talk_received(npc, by)

const URL := "wss://table-forge-world.alejogamex.workers.dev/"

var online := false
var is_host := false
var my_id := ""
var device := "pc"
var _ws := WebSocketClient.new()
var _retry := 4.0
var _label: Label
var _spawn := Vector3(0, 0, 8)


func _ready() -> void:
	# Id unico por sessao: OS.get_unique_id() no navegador pode repetir
	# entre aparelhos e os dois se acharem host (equipe some num deles).
	randomize()
	my_id = "%s-%d-%d" % [OS.get_unique_id(), OS.get_ticks_msec(), randi()]
	_ws.connect("connection_established", self, "_on_open")
	_ws.connect("connection_closed", self, "_on_closed")
	_ws.connect("connection_error", self, "_on_closed")
	_ws.connect("data_received", self, "_on_data")
	_make_status_label()
	_connect()


func setup(spawn: Vector3, is_touch: bool) -> void:
	_spawn = spawn
	device = "celular" if is_touch else "pc"


func _connect() -> void:
	# Nunca reconectar por cima de uma conexao em andamento: o retry
	# chamava connect_to_url de novo no primeiro frame e quebrava o
	# WebSocket (ERR_ALREADY_IN_USE), matando o sync PC <-> celular.
	if _ws.get_connection_status() != WebSocketClient.CONNECTION_DISCONNECTED:
		return
	_set_status("Mundo: conectando...")
	_ws.connect_to_url(URL)


func _process(delta: float) -> void:
	_ws.poll()
	if not online:
		_retry -= delta
		if _retry <= 0.0:
			_retry = 4.0
			_connect()


func _on_open(_protocol: String) -> void:
	online = true
	_send({"t": "hello", "id": my_id, "name": "Caleu", "device": device,
		"x": _spawn.x, "z": _spawn.z, "ry": 0.0})


func _on_closed(_was_clean := false) -> void:
	if online:
		online = false
		is_host = false
		_set_status("Mundo: offline (solo), reconectando...")
		emit_signal("online_changed", 0)


func _on_data() -> void:
	# Drena TODOS os pacotes da fila: ler um so por sinal acumula atraso
	# e o follower fica preso em posicao velha dos NPCs.
	while _ws.get_peer(1).get_available_packet_count() > 0:
		_handle_packet(_ws.get_peer(1).get_packet())


func _handle_packet(pkt: PoolByteArray) -> void:
	var parsed = JSON.parse(pkt.get_string_from_utf8())
	if parsed.error != OK or typeof(parsed.result) != TYPE_DICTIONARY:
		return
	var m: Dictionary = parsed.result
	match String(m.get("t", "")):
		"snapshot":
			# Servidor e a autoridade da equipe: ninguem e host.
			is_host = false
			_set_status("Mundo sincronizado - %d online" % (m.get("players", []) as Array).size())
			emit_signal("snapshot", m)
			if m.get("npcs") != null:
				emit_signal("npcs_received", m.get("npcs", []))
		"join":
			emit_signal("player_joined", m.get("player", {}))
			emit_signal("online_changed", int(m.get("online", 0)))
		"leave":
			emit_signal("player_left", String(m.get("id", "")))
			emit_signal("online_changed", int(m.get("online", 0)))
		"online":
			_set_status("Mundo sincronizado - %d online" % int(m.get("online", 0)))
			emit_signal("online_changed", int(m.get("online", 0)))
		"pos":
			emit_signal("player_moved", m)
		"npcs":
			emit_signal("npcs_received", m.get("list", []))
		"host":
			is_host = false
			emit_signal("host_changed", String(m.get("host", "")))
		"crystals":
			emit_signal("crystals_changed", m.get("crystals", []), String(m.get("by", "")))
		"reset":
			emit_signal("world_reset", String(m.get("by", "")))
		"talk":
			emit_signal("talk_received", String(m.get("npc", "")), String(m.get("by", "")))


func _send(obj: Dictionary) -> void:
	if online:
		_ws.get_peer(1).put_packet(JSON.print(obj).to_utf8())


func send_pos(pos: Vector3, ry: float, walking: bool) -> void:
	_send({"t": "pos", "x": pos.x, "z": pos.z, "ry": ry, "walking": walking})


func send_npcs(_list: Array) -> void:
	pass # servidor transmite a equipe; cliente nunca manda posicao de NPC


func collect(i: int) -> void:
	_send({"t": "collect", "i": i})


func reset_world() -> void:
	_send({"t": "reset"})


func talk(npc: String) -> void:
	_send({"t": "talk", "npc": npc})


func _make_status_label() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 6
	add_child(layer)
	_label = Label.new()
	_label.add_color_override("font_color", Color(0.55, 1.0, 0.7))
	_label.add_color_override("font_color_shadow", Color(0, 0, 0))
	_label.set("custom_constants/shadow_offset_x", 1)
	_label.set("custom_constants/shadow_offset_y", 1)
	layer.add_child(_label)
	get_tree().get_root().connect("size_changed", self, "_layout_status")
	_layout_status()


func _layout_status() -> void:
	if _label == null:
		return
	var vp := get_viewport().get_visible_rect().size
	_label.rect_position = Vector2(max(14.0, vp.x - 330.0), 48)
	_label.rect_size = Vector2(316, 24)
	_label.align = Label.ALIGN_RIGHT


func _set_status(text: String) -> void:
	if _label != null:
		_label.text = text
