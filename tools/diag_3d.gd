extends Spatial

# Diagnostico temporario: prova modelos 3D, movimento, quest, dialogo e screenshot.

var main


func _ready() -> void:
	main = load("res://Main.tscn").instance()
	add_child(main)
	yield(get_tree().create_timer(0.4), "timeout")
	var player = main.get_node("Player")
	var npc = main.get_node("NPC")
	var hud = main.get_node("HUD")
	var quest = main.get_node("QuestForge")

	for who in [player, npc]:
		var model = who.get_node_or_null("Model3D")
		var meshes := 0
		if model != null:
			meshes = _count_meshes(model)
		print("DIAG3D ", who.name, " model=", model != null, " meshes=", meshes, " sprite_visible=", who.get_node("Sprite").visible)

	# Movimento: segurar direita por 0.5s
	var start_x: float = player.global_transform.origin.x
	Input.action_press("ui_right")
	yield(get_tree().create_timer(0.5), "timeout")
	Input.action_release("ui_right")
	print("DIAG3D moved_dx=", player.global_transform.origin.x - start_x, " leg_swing=", player._model["leg_l"].rotation.x)

	# Quest: teleportar pro cristal verde e esperar coleta
	player.global_transform.origin = Vector3(-8, 0, -3)
	yield(get_tree().create_timer(0.4), "timeout")
	print("DIAG3D quest_collected=", quest._collected, " objective=", quest._objective_label.text)

	# Dialogo: perto do NPC + _try_talk (mesmo caminho da tecla E)
	player.global_transform.origin = npc.global_transform.origin + Vector3(0, 0, 1.5)
	main._try_talk(true)
	yield(get_tree().create_timer(0.2), "timeout")
	print("DIAG3D dialog_visible=", hud.is_dialog_visible())
	hud.hide_dialog()

	var scenery = main.get_node_or_null("Scenery3D")
	print("DIAG3D scenery=", scenery != null, " scenery_meshes=", _count_meshes(scenery) if scenery != null else 0, " quest_meshes=", _count_meshes(quest))
	# Arrumar cena pra foto do mundo: praca, forja, casas e arvores atras
	player.global_transform.origin = Vector3(-0.9, 0, -4.2)
	player.set_physics_process(false)
	player._model["root"].rotation.y = 0.35
	for key in ["leg_l", "leg_r", "arm_l", "arm_r"]:
		player._model[key].rotation.x = 0.0
	npc.global_transform.origin = Vector3(1.1, 0, -4.9)
	npc._pause = 999.0
	npc._model["root"].rotation.y = -0.35
	main.get_node("CameraRig").snap_to(Vector3(0, 0, -4.5))
	yield(get_tree().create_timer(0.8), "timeout")
	yield(get_tree(), "idle_frame")
	yield(get_tree(), "idle_frame")
	var img := get_viewport().get_texture().get_data()
	img.flip_y()
	var err := img.save_png("res://logs/diag-3d.png")
	print("DIAG3D screenshot_err=", err, " size=", img.get_size())
	get_tree().quit()


func _count_meshes(node: Node) -> int:
	var n := 1 if node is MeshInstance else 0
	for child in node.get_children():
		n += _count_meshes(child)
	return n
