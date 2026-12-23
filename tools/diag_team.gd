extends Spatial

func _ready() -> void:
	var main = load("res://Main.tscn").instance()
	add_child(main)
	for i in range(10):
		yield(get_tree().create_timer(1.0), "timeout")
		print("DIAGTEAM t=", i + 1, " status=", main.world._ws.get_connection_status(), " online=", main.world.online, " remotes=", main._remotes.size(), " remote_npcs=", main._remote_npcs.size())
	var team = main.get_node_or_null("TeamNPCs")
	print("DIAGTEAM team=", team != null)
	if team != null:
		print("DIAGTEAM members=", team._members.size(), " following=", team._following)
		for m in team._members:
			var h = m["holder"]
			var meshes := 0
			var stack := [h]
			while not stack.empty():
				var n = stack.pop_back()
				if n is MeshInstance:
					meshes += 1
				for c in n.get_children():
					stack.append(c)
			print("DIAGTEAM ", m["spec"]["name"], " pos=", h.translation, " visible=", h.visible, " root_scale=", m["root"].scale, " meshes=", meshes)
	print("DIAGTEAM world_online=", main.world.online if main.world != null else "null", " remote_npcs=", main._remote_npcs.size())
	get_tree().quit()
