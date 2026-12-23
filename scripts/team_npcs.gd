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
var _rng := RandomNumberGenerator.new()
var _player_pos := Vector3(0, 0, 8)
var _has_player := false
var _following := false


func _ready() -> void:
	_rng.seed = 20261223
	for spec in _roster():
		_spawn(spec)


# Follower do mundo sincronizado: posicoes vem do host (main.gd aplica),
# aqui so anima. Sem host fresco, volta a viver local (nunca some do mapa).
func set_following(v: bool) -> void:
	_following = v


func set_player_position(pos: Vector3) -> void:
	_player_pos = pos
	_has_player = true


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

	var behavior: Dictionary = _behavior(spec["accessory"])
	_members.append({
		"spec": spec,
		"holder": holder,
		"root": root,
		"base_y": 0.0,
		"base_scale": root.scale,
		"phase": float(_members.size()) * 0.7,
		"celebrate_until": 0.0,
		"home": spec["pos"],
		"target": spec["pos"],
		"velocity": Vector3.ZERO,
		"yaw": 0.0,
		"wait": _rng.randf_range(0.4, 2.4),
		"moving": false,
		"behavior": behavior,
	})


# Personalidade de cada um virando movimento: ritmo, raio de passeio,
# tempo parado observando/trabalhando e gesto proprio quando esta idle.
func _behavior(accessory: String) -> Dictionary:
	match accessory:
		"dnak": return {"speed": 0.85, "radius": 1.7, "wait_min": 2.2, "wait_max": 4.5, "bob": 5.0}
		"atlas": return {"speed": 1.05, "radius": 2.3, "wait_min": 2.8, "wait_max": 5.5, "bob": 6.0}
		"forja": return {"speed": 1.15, "radius": 1.5, "wait_min": 2.4, "wait_max": 4.2, "bob": 7.0}
		"rec": return {"speed": 1.35, "radius": 2.1, "wait_min": 1.6, "wait_max": 3.4, "bob": 7.5}
		"gatillo": return {"speed": 2.15, "radius": 2.6, "wait_min": 0.7, "wait_max": 1.8, "bob": 11.0}
		"pixel": return {"speed": 1.55, "radius": 2.4, "wait_min": 1.2, "wait_max": 2.8, "bob": 9.0}
		"radar": return {"speed": 0.75, "radius": 1.8, "wait_min": 3.2, "wait_max": 6.0, "bob": 4.5}
		"base": return {"speed": 1.0, "radius": 2.0, "wait_min": 2.0, "wait_max": 4.0, "bob": 6.0}
		"ponte": return {"speed": 1.25, "radius": 2.2, "wait_min": 1.5, "wait_max": 3.2, "bob": 7.0}
		"fecho": return {"speed": 0.9, "radius": 1.9, "wait_min": 2.6, "wait_max": 5.0, "bob": 5.0}
		"escudo": return {"speed": 1.1, "radius": 1.35, "wait_min": 2.2, "wait_max": 4.4, "bob": 6.0}
	return {"speed": 1.0, "radius": 1.8, "wait_min": 2.0, "wait_max": 4.0, "bob": 6.0}


func _pick_target(m: Dictionary) -> void:
	var b: Dictionary = m["behavior"]
	var home: Vector3 = m["home"]
	var angle := _rng.randf_range(0.0, TAU)
	var dist := _rng.randf_range(0.45, 1.0) * float(b["radius"])
	var target := home + Vector3(cos(angle) * dist, 0, sin(angle) * dist * 0.72)
	# Vivem na praca da forja, sem atravessar o mapa nem sumir da cena.
	target.x = clamp(target.x, -9.2, 9.2)
	target.z = clamp(target.z, -9.4, -1.4)
	m["target"] = target


func _turn_toward(m: Dictionary, desired_yaw: float, delta: float, rate: float = 7.0) -> void:
	var diff := wrapf(desired_yaw - float(m["yaw"]), -PI, PI)
	m["yaw"] = float(m["yaw"]) + clamp(diff, -rate * delta, rate * delta)


func _process(delta: float) -> void:
	_time += delta
	for m in _members:
		_live(m, delta)


func _live(m: Dictionary, delta: float) -> void:
	var holder: Spatial = m["holder"]
	var root: Spatial = m["root"]
	var spec: Dictionary = m["spec"]
	var b: Dictionary = m["behavior"]
	var pos: Vector3 = holder.translation
	# Watchdog: fora da praca ou NaN (posicao remota velha/invalida) volta pra casa.
	if is_nan(pos.x) or is_nan(pos.z) or abs(pos.x) > 12.0 or pos.z < -12.0 or pos.z > 2.0:
		holder.translation = m["home"]
		m["target"] = m["home"]
		m["velocity"] = Vector3.ZERO
		pos = holder.translation
	var celebrating: bool = _time < float(m["celebrate_until"])
	holder.visible = true # equipe nunca some do mapa
	if _following:
		_animate(m, delta, celebrating, false)
		return
	var player_dist := 999.0
	if _has_player:
		player_dist = Vector2(_player_pos.x - pos.x, _player_pos.z - pos.z).length()

	# Perto do jogador, param a rotina e olham pra ele (PONTE chega junto).
	var greeting: bool = _has_player and player_dist < 3.8 and not celebrating
	if greeting and spec["accessory"] == "ponte" and player_dist > 2.1:
		m["target"] = _player_pos
		m["wait"] = 0.0
	elif greeting:
		m["wait"] = max(float(m["wait"]), 0.35)
		m["velocity"] = Vector3.ZERO
		_turn_toward(m, atan2(_player_pos.x - pos.x, _player_pos.z - pos.z), delta, 8.0)

	var to_target: Vector3 = m["target"] - pos
	to_target.y = 0.0
	var dist := to_target.length()
	m["moving"] = false
	if not greeting or (spec["accessory"] == "ponte" and player_dist > 2.1):
		if float(m["wait"]) > 0.0:
			m["wait"] = float(m["wait"]) - delta
			m["velocity"] = Vector3.ZERO
			if float(m["wait"]) <= 0.0:
				_pick_target(m)
		elif dist < 0.14:
			m["wait"] = _rng.randf_range(float(b["wait_min"]), float(b["wait_max"]))
			m["velocity"] = Vector3.ZERO
		else:
			var dir := to_target / dist
			# Desvia dos colegas pra nao atravessar ninguem no passeio.
			for other in _members:
				if other == m:
					continue
				var op: Vector3 = other["holder"].translation
				var away := Vector3(pos.x - op.x, 0, pos.z - op.z)
				var gap := away.length()
				var min_gap := 1.55 if spec["accessory"] == "dnak" or other["spec"]["accessory"] == "dnak" else 0.95
				if gap > 0.01 and gap < min_gap:
					dir = (dir + away.normalized() * (min_gap - gap) * 1.6).normalized()
			var speed := float(b["speed"]) * clamp(dist / 0.8, 0.35, 1.0)
			var desired: Vector3 = dir * speed
			m["velocity"] = (m["velocity"] as Vector3).linear_interpolate(desired, clamp(delta * 5.0, 0.0, 1.0))
			holder.translation = pos + m["velocity"] * delta
			holder.translation.x = clamp(holder.translation.x, -9.4, 9.4)
			holder.translation.z = clamp(holder.translation.z, -9.6, -1.2)
			_turn_toward(m, atan2(dir.x, dir.z), delta, 6.5)
			m["moving"] = true

	_animate(m, delta, celebrating, greeting)


func _animate(m: Dictionary, delta: float, celebrating: bool, greeting: bool) -> void:
	var root: Spatial = m["root"]
	var spec: Dictionary = m["spec"]
	var b: Dictionary = m["behavior"]
	var acc: String = spec["accessory"]
	var phase := float(m["phase"])
	var moving: bool = m["moving"]
	var t := _time
	var bob := 0.0
	var pitch := 0.0
	var roll := 0.0
	var squash := 1.0
	var extra_yaw := 0.0

	if moving:
		var f := float(b["bob"])
		bob = abs(sin(t * f + phase)) * (0.085 if acc == "dnak" else 0.065)
		roll = sin(t * f + phase) * 0.075
		pitch = 0.07 + sin(t * f * 2.0 + phase) * 0.025
		squash = 1.0 + sin(t * f * 2.0 + phase) * 0.025
		if acc == "gatillo":
			bob += abs(sin(t * 11.0 + phase)) * 0.09
		elif acc == "pixel":
			roll *= 1.7
		elif acc == "fecho" or acc == "escudo":
			roll *= 0.45
	else:
		# Respiracao viva + gesto de trabalho/personalidade de cada setor.
		bob = (sin(t * 2.2 + phase) * 0.5 + 0.5) * 0.028
		squash = 1.0 + sin(t * 2.2 + phase) * 0.012
		match acc:
			"dnak":
				roll = sin(t * 1.5 + phase) * 0.035
				if fmod(t + phase, 7.0) < 0.55:
					bob += sin(fmod(t + phase, 7.0) / 0.55 * PI) * 0.16
			"atlas":
				extra_yaw = sin(t * 0.65 + phase) * 0.55
				pitch = sin(t * 1.3 + phase) * 0.04
			"forja":
				var hammer := max(0.0, sin(t * 6.5 + phase))
				pitch = hammer * hammer * 0.30
				bob += hammer * 0.035
				squash -= hammer * 0.035
			"rec":
				extra_yaw = sin(t * 1.8 + phase) * 0.28
				roll = sin(t * 3.6 + phase) * 0.05
			"gatillo":
				bob += abs(sin(t * 8.0 + phase)) * 0.10
				roll = sin(t * 8.0 + phase) * 0.10
			"pixel":
				var spin_cycle := fmod(t + phase, 6.0)
				if spin_cycle < 0.7:
					extra_yaw = spin_cycle / 0.7 * TAU
					bob += sin(spin_cycle / 0.7 * PI) * 0.13
				roll = sin(t * 3.0 + phase) * 0.07
			"radar":
				extra_yaw = sin(t * 0.9 + phase) * 0.85
				pitch = -0.05 + sin(t * 1.8 + phase) * 0.025
			"base":
				pitch = (sin(t * 2.6 + phase) * 0.5 + 0.5) * 0.10
			"ponte":
				roll = sin(t * 2.4 + phase) * 0.09
				bob += abs(sin(t * 4.8 + phase)) * 0.045
			"fecho":
				pitch = (sin(t * 1.1 + phase) * 0.5 + 0.5) * 0.16
			"escudo":
				extra_yaw = sin(t * 1.35 + phase) * 0.48
				bob += abs(sin(t * 5.4 + phase)) * 0.025

	if greeting and not celebrating:
		bob += abs(sin(t * 6.0 + phase)) * (0.05 if acc == "ponte" or acc == "gatillo" else 0.02)
	if celebrating:
		bob = abs(sin(t * 10.0 + phase)) * 0.17
		roll = sin(t * 5.0 + phase) * 0.11
		squash = 1.0 + sin(t * 10.0 + phase) * 0.04

	root.translation.y = float(m["base_y"]) + bob
	root.rotation = Vector3(pitch, float(m["yaw"]) + extra_yaw, roll)
	var base_scale: Vector3 = m["base_scale"]
	root.scale = Vector3(base_scale.x / sqrt(squash), base_scale.y * squash, base_scale.z / sqrt(squash))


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
