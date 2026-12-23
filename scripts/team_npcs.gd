extends Spatial

# Equipe MAVEST dentro do mapa (pedido do BrenC): DnaK GRANDE no centro da
# praca da forja e os 10 agentes PEQUENOS em volta, cada um modelado com as
# caracteristicas do seu setor, no estilo do universo (chibi cabecudo,
# contorno cartoon, quadrado arredondado). Mapa intocado: so NPC.
# Chegar perto + FALAR/E mostra nome, setor e fala; o NPC comemora.

const C3D = preload("res://scripts/character_3d.gd")
const SF = preload("res://scripts/sprite_factory.gd")

var _members := []
var _time := 0.0


func _ready() -> void:
	for spec in _roster():
		_spawn(spec)


func _roster() -> Array:
	# DnaK grande (escala 1.65, gordinho wide 1.25); agentes pequenos (0.72).
	return [
		{"name": "DnaK", "role": "Socio-gerente", "accessory": "dnak",
			"pos": Vector3(0, 0, -5.0), "scale": 1.65, "wide": 1.25,
			"shirt": Color(0.0, 0.48, 0.28), "dark": Color(0.07, 0.07, 0.09),
			"hair": Color(0.12, 0.09, 0.08), "pants": Color(0.14, 0.14, 0.22),
			"accent": Color(0.54, 0.17, 0.89), "skin": Color(0.95, 0.77, 0.61),
			"line": "DnaK, socio do BrenC: cabeca fria, foco e execucao. A equipe ta toda aqui, um setor por cabecudo. Meta 01 primeiro, depois o mundo."},
		{"name": "ATLAS", "role": "Estrategia", "accessory": "atlas",
			"pos": Vector3(-7.5, 0, -7.6), "scale": 0.72, "wide": 1.0,
			"shirt": Color(0.48, 0.12, 0.85), "dark": Color(0.07, 0.07, 0.09),
			"hair": Color(0.20, 0.14, 0.10), "pants": Color(0.12, 0.16, 0.30),
			"accent": Color(1.0, 0.78, 0.20), "skin": Color(0.82, 0.60, 0.44),
			"line": "ATLAS, estrategia: desejo, tentativa, frustracao, solucao. Angulo novo antes de saturar."},
		{"name": "FORJA", "role": "Produtos e funis", "accessory": "forja",
			"pos": Vector3(-5.0, 0, -7.6), "scale": 0.72, "wide": 1.08,
			"shirt": Color(0.90, 0.38, 0.08), "dark": Color(0.55, 0.20, 0.06),
			"hair": Color(0.10, 0.08, 0.07), "pants": Color(0.25, 0.16, 0.12),
			"accent": Color(1.0, 0.55, 0.10), "skin": Color(0.70, 0.48, 0.34),
			"line": "FORJA, produtos e funis: pagina abre no desejo e fecha na mesma frustracao, sem promessa falsa."},
		{"name": "REC", "role": "Conteudo e roteiros", "accessory": "rec",
			"pos": Vector3(-2.5, 0, -7.6), "scale": 0.72, "wide": 1.0,
			"shirt": Color(0.85, 0.12, 0.16), "dark": Color(0.07, 0.07, 0.09),
			"hair": Color(0.30, 0.16, 0.10), "pants": Color(0.18, 0.14, 0.26),
			"accent": Color(1.0, 0.15, 0.25), "skin": Color(0.95, 0.77, 0.61),
			"line": "REC, conteudo: carrossel, Reel com musica e mentor contextualizado. Gravando a saga."},
		{"name": "GATILHO", "role": "Copy", "accessory": "gatillo",
			"pos": Vector3(2.5, 0, -7.6), "scale": 0.72, "wide": 1.0,
			"shirt": Color(1.0, 0.85, 0.05), "dark": Color(0.07, 0.07, 0.09),
			"hair": Color(0.12, 0.10, 0.09), "pants": Color(0.16, 0.15, 0.12),
			"accent": Color(1.0, 0.85, 0.10), "skin": Color(0.88, 0.66, 0.50),
			"line": "GATILHO, copy: gancho honesto na primeira lamina, curiosidade sem enganar ninguem."},
		{"name": "PIXEL", "role": "Criativo e design", "accessory": "pixel",
			"pos": Vector3(5.0, 0, -7.6), "scale": 0.72, "wide": 1.0,
			"shirt": Color(1.0, 0.18, 0.55), "dark": Color(0.75, 0.08, 0.38),
			"hair": Color(0.20, 0.10, 0.35), "pants": Color(0.16, 0.12, 0.30),
			"accent": Color(0.35, 0.90, 1.0), "skin": Color(0.95, 0.77, 0.61),
			"line": "PIXEL, design: criativo bonito, anatomia certa, conhecido na composicao e gate antes de agendar."},
		{"name": "RADAR", "role": "Pesquisa e inteligencia", "accessory": "radar",
			"pos": Vector3(7.5, 0, -7.6), "scale": 0.72, "wide": 1.0,
			"shirt": Color(0.10, 0.28, 0.34), "dark": Color(0.06, 0.16, 0.20),
			"hair": Color(0.14, 0.20, 0.18), "pants": Color(0.10, 0.22, 0.24),
			"accent": Color(0.0, 1.0, 0.75), "skin": Color(0.82, 0.60, 0.44),
			"line": "RADAR, pesquisa: microgrupo antes do mainstream, quem o nicho copia e as influencias dele."},
		{"name": "BASE", "role": "Operacoes e ads", "accessory": "base",
			"pos": Vector3(-6.0, 0, -3.4), "scale": 0.72, "wide": 1.05,
			"shirt": Color(0.04, 0.16, 0.38), "dark": Color(0.03, 0.10, 0.26),
			"hair": Color(0.10, 0.09, 0.08), "pants": Color(0.12, 0.20, 0.16),
			"accent": Color(0.0, 1.0, 0.40), "skin": Color(0.70, 0.48, 0.34),
			"line": "BASE, operacoes e ads: fila, metrica e registro. Ads em todos os dispositivos."},
		{"name": "PONTE", "role": "Suporte e comunidade", "accessory": "ponte",
			"pos": Vector3(-3.8, 0, -3.4), "scale": 0.72, "wide": 1.0,
			"shirt": Color(0.97, 0.97, 0.97), "dark": Color(0.82, 0.84, 0.88),
			"hair": Color(0.42, 0.24, 0.12), "pants": Color(0.28, 0.18, 0.14),
			"accent": Color(1.0, 0.65, 0.25), "skin": Color(0.95, 0.77, 0.61),
			"line": "PONTE, suporte e comunidade: ninguem fica sozinho no perrengue, resposta com carinho e firmeza."},
		{"name": "FECHO", "role": "High-ticket", "accessory": "fecho",
			"pos": Vector3(3.8, 0, -3.4), "scale": 0.72, "wide": 1.0,
			"shirt": Color(0.92, 0.68, 0.18), "dark": Color(0.65, 0.45, 0.08),
			"hair": Color(0.16, 0.12, 0.09), "pants": Color(0.12, 0.11, 0.16),
			"accent": Color(1.0, 0.78, 0.20), "skin": Color(0.88, 0.66, 0.50),
			"line": "FECHO, high-ticket: case real primeiro, depois cobrar caro de quem pode pagar. Sem mentira."},
		{"name": "ESCUDO", "role": "Compliance e seguranca", "accessory": "escudo",
			"pos": Vector3(6.0, 0, -3.4), "scale": 0.72, "wide": 1.08,
			"shirt": Color(0.48, 0.50, 0.56), "dark": Color(0.30, 0.32, 0.38),
			"hair": Color(0.22, 0.22, 0.26), "pants": Color(0.14, 0.18, 0.32),
			"accent": Color(0.30, 0.60, 1.0), "skin": Color(0.82, 0.60, 0.44),
			"line": "ESCUDO, compliance: credencial so no cofre, nada publica sem ordem do BrenC. Defesa em camadas."},
	]


func _spawn(spec: Dictionary) -> void:
	var holder := Spatial.new()
	holder.name = "NPC_" + spec["name"]
	holder.translation = spec["pos"]
	add_child(holder)

	var shadow := Sprite3D.new()
	shadow.texture = SF.make_shadow()
	shadow.pixel_size = 0.05 * spec["scale"]
	shadow.rotation_degrees = Vector3(-90, 0, 0)
	shadow.translation = Vector3(0, 0.02, 0)
	shadow.render_priority = -1
	holder.add_child(shadow)

	var model: Dictionary = C3D.build_agent(spec)
	var root: Spatial = model["root"]
	root.scale = Vector3.ONE * (1.12 * spec["scale"])
	holder.add_child(root)
	# Funde as pecas estaticas por material: 11 bonecos leves no navegador.
	C3D.merge_static(root)

	# Placa com o nome sobre a cabeca, sempre virada pra camera.
	var label := Label3D.new()
	label.text = spec["name"]
	label.pixel_size = 0.006 if spec["scale"] < 1.0 else 0.009
	label.billboard = 1
	label.shaded = false
	label.double_sided = true
	label.modulate = Color(1, 1, 1)
	label.outline_modulate = Color(0.05, 0.04, 0.09)
	label.outline_size = 14
	label.render_priority = 2
	label.translation = Vector3(0, 2.55 * spec["scale"], 0)
	holder.add_child(label)

	_members.append({
		"spec": spec,
		"holder": holder,
		"root": root,
		"base_y": 0.0,
		"phase": float(_members.size()) * 0.7,
		"celebrate_until": 0.0,
	})


func _process(delta: float) -> void:
	_time += delta
	for m in _members:
		var root: Spatial = m["root"]
		var celebrating: bool = _time < m["celebrate_until"]
		var amp := 0.16 if celebrating else 0.035
		var speed := 10.0 if celebrating else 2.4
		root.translation.y = m["base_y"] + abs(sin(_time * speed + m["phase"])) * amp
		root.rotation.z = sin(_time * speed * 0.5 + m["phase"]) * (0.10 if celebrating else 0.03)


# Membro mais perto do jogador dentro do raio, ou {} se nenhum.
func nearest(player_pos: Vector3, max_dist: float) -> Dictionary:
	var best := {}
	var best_dist := max_dist
	for m in _members:
		var p: Vector3 = m["holder"].global_transform.origin
		var d := Vector2(player_pos.x - p.x, player_pos.z - p.z).length()
		if d <= best_dist:
			best_dist = d
			best = m
	return best


func celebrate(member: Dictionary) -> void:
	if member.empty():
		return
	member["celebrate_until"] = _time + 1.4
