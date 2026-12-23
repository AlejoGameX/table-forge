extends Reference

# Modelos 3D chibi nativos do Godot 3.5 (primitivas + malha gerada, sem download).
# Pedido do BrenC: cabecudo tipo chibi, contorno definido estilo cartoon,
# formas quadradas com cantos arredondados (quadrado arredondado em tudo).
# Caleu: jaqueta verde acido, cabelo escuro espetado, faixa, mochila.
# Heart Fliper: manto roxo eletrico, chapeu pontudo, coracao dourado.
# Frente do modelo = +Z local (camera fica em +Z). Leve: ~35 pecas por boneco.

const SKIN := Color(0.95, 0.77, 0.61)
const SKIN_DARK := Color(0.82, 0.60, 0.44)
const EYE := Color(0.10, 0.09, 0.13)
const WHITE := Color(0.98, 0.98, 1.0)
const MOUTH := Color(0.65, 0.27, 0.27)
const BLUSH := Color(0.92, 0.58, 0.53)
const GOLD := Color(1.0, 0.78, 0.20)
const OUTLINE := Color(0.05, 0.04, 0.09)

# Caches do estilo: sem eles cada peca do mundo compilava um shader novo
# e gerava uma malha nova. Com cache, o universo inteiro fica leve.
const _mat_cache := {}
const _mesh_cache := {}


static func _mat(color: Color, emission: float = 0.0, outline_width: float = 0.042) -> SpatialMaterial:
	var key := "%s|%s|%s" % [color.to_html(), emission, outline_width]
	if _mat_cache.has(key):
		return _mat_cache[key]
	var m := SpatialMaterial.new()
	m.albedo_color = color
	m.roughness = 0.9
	if emission > 0.0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy = emission
	# Contorno cartoon: casca expandida preta via shader (Godot 3 nao tem grow),
	# so o verso aparece, desenhando a silhueta definida ao redor da peca.
	var shader := Shader.new()
	shader.code = "shader_type spatial;\nrender_mode cull_front, unshaded;\nuniform vec4 outline_color : hint_color = vec4(0.05, 0.04, 0.09, 1.0);\nuniform float outline_width = " + str(outline_width) + ";\nvoid vertex() { VERTEX += NORMAL * outline_width; }\nvoid fragment() { ALBEDO = outline_color.rgb; }\n"
	var outline := ShaderMaterial.new()
	outline.shader = shader
	m.next_pass = outline
	_mat_cache[key] = m
	return m


# Quadrado com cantos arredondados: cubo subdividido projetado na superficie
# de uma caixa arredondada (ponto preso na caixa interna + raio na normal).
static func _rounded_box_mesh(size: Vector3, roundness: float) -> ArrayMesh:
	var key := "%s|%s" % [size, roundness]
	if _mesh_cache.has(key):
		return _mesh_cache[key]
	var h := size * 0.5
	var r: float = min(h.x, min(h.y, h.z)) * clamp(roundness, 0.05, 0.95)
	var inner := h - Vector3(r, r, r)
	var n := 6
	var verts := PoolVector3Array()
	var normals := PoolVector3Array()
	var uvs := PoolVector2Array()
	var indices := PoolIntArray()
	# [normal, eixo u, eixo v] com u x v = normal
	var faces := [
		[Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 1, 0)],
		[Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 1, 0)],
		[Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)],
		[Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)],
		[Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(0, 0, -1)],
		[Vector3(0, -1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1)],
	]
	for face in faces:
		var nrm: Vector3 = face[0]
		var u: Vector3 = face[1]
		var v: Vector3 = face[2]
		var hn: float = abs(nrm.dot(h))
		var hu: float = abs(u.dot(h))
		var hv: float = abs(v.dot(h))
		var base := verts.size()
		for j in range(n + 1):
			for i in range(n + 1):
				var a := -1.0 + 2.0 * float(i) / float(n)
				var b := -1.0 + 2.0 * float(j) / float(n)
				var p: Vector3 = nrm * hn + u * (a * hu) + v * (b * hv)
				var q := Vector3(
					clamp(p.x, -inner.x, inner.x),
					clamp(p.y, -inner.y, inner.y),
					clamp(p.z, -inner.z, inner.z))
				var d := p - q
				var dir := nrm
				if d.length() > 0.0001:
					dir = d.normalized()
				verts.append(q + dir * r)
				normals.append(dir)
				uvs.append(Vector2((a + 1.0) * 0.5, (b + 1.0) * 0.5))
		for j in range(n):
			for i in range(n):
				var a0 := base + j * (n + 1) + i
				var b0 := a0 + 1
				var c0 := a0 + (n + 1)
				var d0 := c0 + 1
				# Godot: face frontal em sentido horario vista de fora.
				indices.append_array(PoolIntArray([a0, c0, b0, b0, c0, d0]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_mesh_cache[key] = mesh
	return mesh


static func _rbox(parent: Spatial, pos: Vector3, size: Vector3, color: Color, rot: Vector3 = Vector3.ZERO, emission: float = 0.0, roundness: float = 0.55, outline_width: float = 0.042) -> MeshInstance:
	var inst := MeshInstance.new()
	inst.mesh = _rounded_box_mesh(size, roundness)
	inst.material_override = _mat(color, emission, outline_width)
	inst.translation = pos
	inst.rotation_degrees = rot
	parent.add_child(inst)
	return inst


static func _sphere(parent: Spatial, pos: Vector3, radius: float, color: Color, scale_v: Vector3 = Vector3.ONE, emission: float = 0.0, outline_width: float = 0.042) -> MeshInstance:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 14
	mesh.rings = 8
	var inst := MeshInstance.new()
	inst.mesh = mesh
	inst.material_override = _mat(color, emission, outline_width)
	inst.translation = pos
	inst.scale = scale_v
	parent.add_child(inst)
	return inst


static func _cone(parent: Spatial, pos: Vector3, top_r: float, bottom_r: float, height: float, color: Color, rot: Vector3 = Vector3.ZERO, emission: float = 0.0, outline_width: float = 0.042) -> MeshInstance:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_r
	mesh.bottom_radius = bottom_r
	mesh.height = height
	mesh.radial_segments = 12
	var inst := MeshInstance.new()
	inst.mesh = mesh
	inst.material_override = _mat(color, emission, outline_width)
	inst.translation = pos
	inst.rotation_degrees = rot
	parent.add_child(inst)
	return inst


static func _prism(parent: Spatial, pos: Vector3, size: Vector3, color: Color, rot: Vector3 = Vector3.ZERO, emission: float = 0.0, outline_width: float = 0.042) -> MeshInstance:
	var mesh := PrismMesh.new()
	mesh.size = size
	var inst := MeshInstance.new()
	inst.mesh = mesh
	inst.material_override = _mat(color, emission, outline_width)
	inst.translation = pos
	inst.rotation_degrees = rot
	parent.add_child(inst)
	return inst


static func _pivot(parent: Spatial, pos: Vector3) -> Spatial:
	var p := Spatial.new()
	p.translation = pos
	parent.add_child(p)
	return p


# kind: "caleu" ou "heart"
# Proporcao chibi: cabeca gigante (mais da metade da altura), corpo curtinho.
# Devolve dict com root e pivots para animar (arm_l, arm_r, leg_l, leg_r, head, body).
static func build(kind: String) -> Dictionary:
	var is_caleu := kind == "caleu"
	var shirt := Color(0.0, 0.85, 0.34) if is_caleu else Color(0.54, 0.17, 0.89)
	var shirt_dark := Color(0.0, 0.55, 0.22) if is_caleu else Color(0.34, 0.08, 0.60)
	var hair := Color(0.15, 0.11, 0.09) if is_caleu else Color(0.45, 0.24, 0.10)
	var pants := Color(0.16, 0.16, 0.24) if is_caleu else Color(0.22, 0.12, 0.38)
	var shoe := Color(0.29, 0.18, 0.11) if is_caleu else Color(0.16, 0.10, 0.28)

	var root := Spatial.new()
	root.name = "Model3D"
	root.scale = Vector3.ONE * 1.12
	var body := Spatial.new()
	body.name = "Body"
	root.add_child(body)

	# Perninhas curtas (pivots no quadril, y=0.40) + sapatinhos arredondados
	var leg_l := _pivot(body, Vector3(-0.16, 0.40, 0))
	var leg_r := _pivot(body, Vector3(0.16, 0.40, 0))
	for leg in [leg_l, leg_r]:
		_rbox(leg, Vector3(0, -0.17, 0), Vector3(0.25, 0.38, 0.27), pants, Vector3.ZERO, 0.0, 0.8)
		_rbox(leg, Vector3(0, -0.35, 0.07), Vector3(0.30, 0.16, 0.46), shoe, Vector3.ZERO, 0.0, 0.85)

	# Tronquinho quadrado arredondado
	if is_caleu:
		_rbox(body, Vector3(0, 0.68, 0), Vector3(0.70, 0.56, 0.46), shirt, Vector3.ZERO, 0.0, 0.6)
		_rbox(body, Vector3(0, 0.68, 0.235), Vector3(0.15, 0.46, 0.05), shirt_dark, Vector3.ZERO, 0.0, 0.9) # ziper
		_rbox(body, Vector3(0, 0.44, 0), Vector3(0.72, 0.14, 0.48), Color(0.23, 0.16, 0.12), Vector3.ZERO, 0.0, 0.7) # cinto
		_rbox(body, Vector3(0, 0.44, 0.25), Vector3(0.16, 0.11, 0.05), GOLD, Vector3.ZERO, 0.0, 0.8) # fivela
		# Mochila atras (-Z) com cristalzinho verde
		_rbox(body, Vector3(0, 0.72, -0.36), Vector3(0.54, 0.58, 0.26), Color(0.20, 0.16, 0.30), Vector3.ZERO, 0.0, 0.65)
		_prism(body, Vector3(0, 1.10, -0.36), Vector3(0.22, 0.36, 0.22), Color(0.0, 1.0, 0.4), Vector3(0, 45, 0), 0.8)
	else:
		# Manto curtinho afunilado roxo com barra dourada
		_cone(body, Vector3(0, 0.64, 0), 0.30, 0.50, 0.62, shirt)
		_cone(body, Vector3(0, 0.36, 0), 0.49, 0.54, 0.12, GOLD)
		_rbox(body, Vector3(0, 0.90, 0), Vector3(0.62, 0.26, 0.44), shirt_dark, Vector3.ZERO, 0.0, 0.7) # ombros
		# Coracao dourado no peito: 2 esferas + prisma virado
		_sphere(body, Vector3(-0.10, 0.80, 0.36), 0.11, GOLD, Vector3.ONE, 0.55)
		_sphere(body, Vector3(0.10, 0.80, 0.36), 0.11, GOLD, Vector3.ONE, 0.55)
		_prism(body, Vector3(0, 0.64, 0.38), Vector3(0.27, 0.28, 0.11), GOLD, Vector3(0, 0, 180), 0.55)

	# Bracinhos curtos (pivots no ombro, y=0.88)
	var arm_l := _pivot(body, Vector3(-0.44, 0.88, 0))
	var arm_r := _pivot(body, Vector3(0.44, 0.88, 0))
	for arm in [arm_l, arm_r]:
		_rbox(arm, Vector3(0, -0.13, 0), Vector3(0.23, 0.30, 0.26), shirt_dark, Vector3.ZERO, 0.0, 0.85) # manga
		_sphere(arm, Vector3(0, -0.36, 0), 0.12, SKIN) # maozinha redonda

	# Cabecao chibi: quadrado arredondado gigante
	var head := _pivot(body, Vector3(0, 0.98, 0))
	_rbox(head, Vector3(0, 0.0, 0), Vector3(0.24, 0.18, 0.24), SKIN_DARK, Vector3.ZERO, 0.0, 0.8) # pescocinho
	_rbox(head, Vector3(0, 0.52, 0), Vector3(1.08, 0.98, 0.96), SKIN, Vector3.ZERO, 0.0, 0.62)
	# Olhoes, brilho, bochechas, boquinha (frente +Z)
	_sphere(head, Vector3(-0.21, 0.52, 0.45), 0.085, EYE, Vector3(0.85, 1.25, 0.55))
	_sphere(head, Vector3(0.21, 0.52, 0.45), 0.085, EYE, Vector3(0.85, 1.25, 0.55))
	_sphere(head, Vector3(-0.185, 0.58, 0.50), 0.030, WHITE)
	_sphere(head, Vector3(0.235, 0.58, 0.50), 0.030, WHITE)
	_sphere(head, Vector3(-0.36, 0.36, 0.42), 0.075, BLUSH, Vector3(1.15, 0.7, 0.45))
	_sphere(head, Vector3(0.36, 0.36, 0.42), 0.075, BLUSH, Vector3(1.15, 0.7, 0.45))
	_rbox(head, Vector3(0, 0.32, 0.47), Vector3(0.14, 0.05, 0.05), MOUTH, Vector3.ZERO, 0.0, 0.9)
	# Cabelo: calota quadrada arredondada + franja em blocos + laterais
	_rbox(head, Vector3(0, 0.86, -0.08), Vector3(1.14, 0.52, 1.00), hair, Vector3(-6, 0, 0), 0.0, 0.7)
	_rbox(head, Vector3(-0.34, 0.82, 0.40), Vector3(0.36, 0.30, 0.22), hair, Vector3(-10, 0, 8), 0.0, 0.8)
	_rbox(head, Vector3(0.0, 0.88, 0.42), Vector3(0.38, 0.30, 0.22), hair, Vector3(-12, 0, 0), 0.0, 0.8)
	_rbox(head, Vector3(0.34, 0.82, 0.40), Vector3(0.36, 0.30, 0.22), hair, Vector3(-10, 0, -8), 0.0, 0.8)
	_rbox(head, Vector3(-0.55, 0.52, -0.06), Vector3(0.16, 0.62, 0.42), hair, Vector3.ZERO, 0.0, 0.8)
	_rbox(head, Vector3(0.55, 0.52, -0.06), Vector3(0.16, 0.62, 0.42), hair, Vector3.ZERO, 0.0, 0.8)
	if is_caleu:
		# Espetos gordos + faixa verde na testa
		_cone(head, Vector3(-0.26, 1.24, -0.06), 0.0, 0.17, 0.44, hair, Vector3(0, 0, 16))
		_cone(head, Vector3(0.02, 1.32, -0.08), 0.0, 0.18, 0.52, hair, Vector3(-8, 0, 0))
		_cone(head, Vector3(0.30, 1.22, -0.04), 0.0, 0.16, 0.40, hair, Vector3(0, 0, -18))
		_rbox(head, Vector3(0, 0.76, 0.47), Vector3(0.92, 0.13, 0.10), Color(0.0, 0.85, 0.34), Vector3.ZERO, 0.0, 0.85)
	else:
		# Chapeu pontudo roxo com cristal dourado na ponta
		_cone(head, Vector3(0, 1.02, -0.04), 0.58, 0.64, 0.14, shirt_dark)
		_cone(head, Vector3(0, 1.42, -0.06), 0.03, 0.46, 0.80, shirt, Vector3(-10, 0, 6))
		_prism(head, Vector3(0.14, 1.86, -0.16), Vector3(0.20, 0.32, 0.20), GOLD, Vector3(0, 45, 0), 0.7)

	return {
		"root": root,
		"body": body,
		"head": head,
		"arm_l": arm_l,
		"arm_r": arm_r,
		"leg_l": leg_l,
		"leg_r": leg_r,
	}


# Equipe MAVEST no estilo do universo: chibi cabecudo, contorno cartoon,
# quadrado arredondado. DnaK grande (gordinho, jaqueta oversized verde neon/
# roxo eletrico, corrente dourada, orelhinha de porco verde neon, helix DNA);
# 10 agentes pequenos, cada um com cor, acessorio e emblema do seu setor.
static func build_agent(spec: Dictionary) -> Dictionary:
	var shirt: Color = spec["shirt"]
	var dark: Color = spec["dark"]
	var hair: Color = spec["hair"]
	var pants: Color = spec["pants"]
	var accent: Color = spec["accent"]
	var skin: Color = spec.get("skin", SKIN)
	var acc: String = spec["accessory"]
	var wide: float = spec.get("wide", 1.0)

	var root := Spatial.new()
	root.name = "Model3D"
	root.scale = Vector3.ONE * 1.12
	var body := Spatial.new()
	body.name = "Body"
	root.add_child(body)

	var leg_l := _pivot(body, Vector3(-0.16 * wide, 0.40, 0))
	var leg_r := _pivot(body, Vector3(0.16 * wide, 0.40, 0))
	for leg in [leg_l, leg_r]:
		_rbox(leg, Vector3(0, -0.17, 0), Vector3(0.25, 0.38, 0.27), pants, Vector3.ZERO, 0.0, 0.8)
		# Tenis chunky (DnaK) / sapatinho arredondado (equipe)
		var shoe_size := Vector3(0.38, 0.20, 0.56) if acc == "dnak" else Vector3(0.30, 0.16, 0.46)
		_rbox(leg, Vector3(0, -0.35, 0.08), shoe_size, accent if acc == "dnak" else dark, Vector3.ZERO, 0.0, 0.85)
		_rbox(leg, Vector3(0, -0.44, 0.08), Vector3(shoe_size.x + 0.04, 0.07, shoe_size.z + 0.04), WHITE, Vector3.ZERO, 0.0, 0.9)

	# Fotos Time de Agentes: pelucia bege, roupa individual; jaqueta/colete
	# preto aberto so em DnaK, ATLAS, FORJA, REC e GATILHO.
	var fur := Color(0.96, 0.89, 0.76)
	var jacket := acc in ["dnak", "atlas", "forja", "rec", "gatillo"]
	_rbox(body, Vector3(0, 0.68, 0), Vector3(0.72 * wide, 0.58, 0.48), shirt, Vector3.ZERO, 0.0, 0.65)
	if jacket:
		_rbox(body, Vector3(-0.30 * wide, 0.68, 0.10), Vector3(0.24, 0.60, 0.42), Color(0.07, 0.07, 0.09), Vector3(0, -10, 0), 0.0, 0.7)
		_rbox(body, Vector3(0.30 * wide, 0.68, 0.10), Vector3(0.24, 0.60, 0.42), Color(0.07, 0.07, 0.09), Vector3(0, 10, 0), 0.0, 0.7)
		_rbox(body, Vector3(0, 0.68, -0.20), Vector3(0.74 * wide, 0.60, 0.16), Color(0.07, 0.07, 0.09), Vector3.ZERO, 0.0, 0.7)
	if acc == "atlas":
		_prism(body, Vector3(0.30 * wide, 0.78, 0.34), Vector3(0.20, 0.20, 0.05), Color(0.54, 0.17, 0.89), Vector3(0, 0, 45), 0.5)
	if acc == "pixel":
		_rbox(body, Vector3(0.18, 0.66, 0.26), Vector3(0.20, 0.20, 0.05), shirt.darkened(0.15), Vector3.ZERO, 0.0, 0.8)

	var arm_l := _pivot(body, Vector3(-0.44 * wide, 0.88, 0))
	var arm_r := _pivot(body, Vector3(0.44 * wide, 0.88, 0))
	for arm in [arm_l, arm_r]:
		_rbox(arm, Vector3(0, -0.13, 0), Vector3(0.27, 0.34, 0.29), Color(0.07, 0.07, 0.09) if jacket else shirt, Vector3.ZERO, 0.0, 0.85)
		_sphere(arm, Vector3(0, -0.38, 0), 0.13, fur)
	# Braco direito levantado acenando (pose fixa, fundida depois)
	arm_r.rotation_degrees = Vector3(-150, 0, -18)

	var head := _pivot(body, Vector3(0, 0.98, 0))
	# Raca das fotos: pelucia bege redonda, focinho porquinho verde neon,
	# orelhas pontudas felpudas pontas verdes, blush/listras, bone preto.
	_sphere(head, Vector3(0, 0.52, 0), 0.56, fur, Vector3(1.08 * wide, 0.96, 0.90))
	if acc == "dnak":
		for i in range(10):
			var aa := TAU * float(i) / 10.0
			_sphere(head, Vector3(cos(aa) * 0.58, 0.52 + sin(aa) * 0.50, -0.10), 0.20, fur.darkened(0.04), Vector3.ONE)
	for side in [-1.0, 1.0]:
		_cone(head, Vector3(side * 0.48 * wide, 1.08, -0.02), 0.02, 0.24, 0.58, fur, Vector3(0, 0, side * -18.0))
		_cone(head, Vector3(side * 0.58 * wide, 1.28, -0.02), 0.01, 0.13, 0.30, Color(0.05, 0.10, 0.08) if acc == "fecho" else Color(0.0, 0.95, 0.35), Vector3(0, 0, side * -18.0), 0.25)
	if acc == "escudo":
		_sphere(head, Vector3(0, 0.92, -0.03), 0.56, Color(0.06, 0.06, 0.08), Vector3(1.05, 0.62, 0.92))
		_rbox(head, Vector3(-0.34, 0.88, 0.43), Vector3(0.16, 0.12, 0.05), Color(0.0, 1.0, 0.4), Vector3(0, 0, -25), 0.4, 0.8)
		_rbox(head, Vector3(0.34, 0.88, 0.43), Vector3(0.16, 0.12, 0.05), Color(0.0, 1.0, 0.4), Vector3(0, 0, 25), 0.4, 0.8)
	elif acc != "ponte":
		_sphere(head, Vector3(0, 0.98, -0.05), 0.50, Color(0.06, 0.06, 0.08), Vector3(1.02, 0.55, 0.92))
		_rbox(head, Vector3(0, 0.91, 0.48), Vector3(0.72, 0.09, 0.34), Color(0.06, 0.06, 0.08), Vector3(-8, 0, 0), 0.0, 0.85)
	_sphere(head, Vector3(-0.23, 0.52, 0.49), 0.085, EYE, Vector3.ONE)
	_sphere(head, Vector3(0.23, 0.52, 0.49), 0.085, EYE, Vector3.ONE)
	_sphere(head, Vector3(-0.20, 0.58, 0.56), 0.028, WHITE)
	_sphere(head, Vector3(0.26, 0.58, 0.56), 0.028, WHITE)
	# Focinho: contorno verde neon; FECHO solido.
	_sphere(head, Vector3(0, 0.43, 0.52), 0.16, Color(0.0, 1.0, 0.35), Vector3(1.25, 0.82, 0.35), 0.55)
	if acc != "fecho":
		_sphere(head, Vector3(0, 0.43, 0.56), 0.135, fur, Vector3(1.25, 0.82, 0.30))
	_sphere(head, Vector3(-0.055, 0.43, 0.61), 0.025, Color(0.0, 0.75, 0.28) if acc != "fecho" else Color(0.05, 0.25, 0.12), Vector3(0.7, 1.2, 0.4), 0.4)
	_sphere(head, Vector3(0.055, 0.43, 0.61), 0.025, Color(0.0, 0.75, 0.28) if acc != "fecho" else Color(0.05, 0.25, 0.12), Vector3(0.7, 1.2, 0.4), 0.4)
	_sphere(head, Vector3(-0.38 * wide, 0.36, 0.45), 0.10, Color(1.0, 0.62, 0.66), Vector3(1.15, 0.75, 0.35))
	_sphere(head, Vector3(0.38 * wide, 0.36, 0.45), 0.10, Color(1.0, 0.62, 0.66), Vector3(1.15, 0.75, 0.35))
	var both_stripes := acc in ["forja", "rec", "radar", "base", "escudo"]
	for side2 in [-1.0, 1.0]:
		if side2 < 0.0 or both_stripes:
			_rbox(head, Vector3(side2 * 0.39 * wide, 0.40, 0.53), Vector3(0.16, 0.035, 0.03), Color(0.0, 1.0, 0.35), Vector3(0, side2 * 18.0, side2 * -18.0), 0.55, 0.9)
			_rbox(head, Vector3(side2 * 0.40 * wide, 0.33, 0.52), Vector3(0.15, 0.035, 0.03), Color(0.0, 1.0, 0.35), Vector3(0, side2 * 18.0, side2 * -18.0), 0.55, 0.9)
	if acc == "dnak":
		_rbox(head, Vector3(-0.23, 0.69, 0.52), Vector3(0.18, 0.035, 0.03), EYE, Vector3(0, 0, 14), 0.0, 0.9)
		_rbox(head, Vector3(0.23, 0.69, 0.52), Vector3(0.18, 0.035, 0.03), EYE, Vector3(0, 0, -14), 0.0, 0.9)
	elif acc != "radar" and acc != "escudo":
		_rbox(head, Vector3(0.25, 0.71, 0.52), Vector3(0.20, 0.04, 0.03), EYE, Vector3(0, 0, 24), 0.0, 0.9)
	if acc == "escudo":
		_sphere(head, Vector3(0, 0.24, 0.50), 0.11, Color(0.25, 0.08, 0.10), Vector3(1.25, 0.85, 0.35))
		_sphere(head, Vector3(0, 0.20, 0.55), 0.07, Color(1.0, 0.45, 0.55), Vector3(1.2, 0.65, 0.35))
	else:
		_rbox(head, Vector3(-0.08, 0.26, 0.52), Vector3(0.17, 0.035, 0.03), EYE, Vector3(0, 0, -18), 0.0, 0.9)
		_rbox(head, Vector3(0.08, 0.26, 0.52), Vector3(0.17, 0.035, 0.03), EYE, Vector3(0, 0, 18), 0.0, 0.9)

	match acc:
		"dnak":
			for i in range(9):
				var a := -1.0 + float(i) * 0.25
				_sphere(body, Vector3(sin(a) * 0.32, 0.94 - cos(a) * 0.14, 0.31), 0.045, Color(0.82,0.84,0.88), Vector3.ONE, 0.35)
			_prism(arm_l, Vector3(-0.08,-0.52,0.24), Vector3(0.62,0.34,0.10), Color(0.25,0.55,1.0), Vector3(0,-28,-18), 0.25)
			_prism(body, Vector3(-0.31*wide,0.78,0.34), Vector3(0.20,0.24,0.05), Color(0.54,0.17,0.89), Vector3.ZERO, 0.4)
		"atlas":
			for i in range(9):
				var a2 := -1.0 + float(i) * 0.25
				_sphere(body, Vector3(sin(a2) * 0.30, 0.94 - cos(a2) * 0.13, 0.31), 0.04, Color(0.82,0.84,0.88), Vector3.ONE, 0.3)
			_cone(arm_l, Vector3(0,-0.52,0.24), 0.28,0.28,0.10, GOLD, Vector3(90,0,0), 0.45)
			_cone(arm_l, Vector3(0,-0.52,0.31), 0.21,0.21,0.05, Color(0.92,0.95,1.0), Vector3(90,0,0), 0.2)
			_prism(arm_l, Vector3(0,-0.52,0.36), Vector3(0.08,0.34,0.04), Color(0.54,0.17,0.89), Vector3(0,0,35), 0.5)
		"forja":
			_rbox(arm_l, Vector3(0,-0.62,0.10), Vector3(0.10,0.66,0.10), Color(0.62,0.42,0.24), Vector3(14,0,18),0,0.85)
			_rbox(arm_l, Vector3(-0.12,-0.94,0.20), Vector3(0.46,0.26,0.26), Color(0.38,0.40,0.46), Vector3(0,0,12),0,0.7)
			for side in [-1.0,1.0]:
				_cone(head, Vector3(side*0.22,1.02,0.42),0.17,0.17,0.10,Color(0.85,0.42,0.12),Vector3(90,0,0),0.3)
				_cone(head, Vector3(side*0.22,1.02,0.48),0.11,0.11,0.04,Color(0.25,0.45,0.55),Vector3(90,0,0),0.3)
		"rec":
			for i in range(8):
				var a3 := -0.9 + float(i)*0.26
				_sphere(body, Vector3(sin(a3)*0.30,0.94-cos(a3)*0.12,0.31),0.038,Color(0.82,0.84,0.88),Vector3.ONE,0.3)
			_rbox(arm_l, Vector3(0,-0.62,0.28),Vector3(0.68,0.42,0.08),Color(0.08,0.08,0.10),Vector3(0,0,-6),0,0.75)
			_rbox(arm_l, Vector3(0,-0.38,0.30),Vector3(0.70,0.16,0.09),Color(0.08,0.08,0.10),Vector3(0,0,14),0,0.75)
			for i in range(4):
				_rbox(arm_l, Vector3(-0.24+float(i)*0.16,-0.38+float(i)*0.035,0.36),Vector3(0.09,0.15,0.04),WHITE if i%2==0 else Color(0.9,0.15,0.18),Vector3(0,0,14),0.25,0.8)
				_rbox(arm_l, Vector3(-0.24+float(i)*0.16,-0.50,0.34),Vector3(0.09,0.12,0.04),Color(0.9,0.15,0.18) if i%2==0 else WHITE,Vector3.ZERO,0.25,0.8)
		"gatillo":
			for i in range(9):
				var a4 := -1.0 + float(i)*0.25
				_sphere(body, Vector3(sin(a4)*0.31,0.94-cos(a4)*0.14,0.31),0.042,Color(0.82,0.84,0.88),Vector3.ONE,0.35)
			_cone(arm_l, Vector3(0,-0.54,0.28),0.34,0.10,0.52,Color(0.45,1.0,0.05),Vector3(90,0,0),0.45)
			_cone(arm_l, Vector3(0,-0.54,0.55),0.36,0.34,0.06,Color(0.06,0.06,0.08),Vector3(90,0,0),0.2)
		"pixel":
			_rbox(arm_l, Vector3(0,-0.58,0.16),Vector3(0.09,0.58,0.09),Color(0.82,0.58,0.32),Vector3(12,0,16),0,0.85)
			_cone(arm_l, Vector3(-0.10,-0.92,0.24),0.02,0.13,0.34,Color(1.0,0.18,0.55),Vector3(180,0,16),0.45)
		"radar":
			_rbox(head, Vector3(0,1.34,0),Vector3(0.07,0.42,0.07),Color(0.06,0.06,0.08),Vector3.ZERO,0,0.9)
			for i in range(16):
				var a5 := TAU*float(i)/16.0
				_sphere(head, Vector3(cos(a5)*0.28,1.78+sin(a5)*0.28,0.05),0.045,Color(0.06,0.06,0.08))
			_rbox(head, Vector3(0,1.78,0.05),Vector3(0.58,0.06,0.06),Color(0.06,0.06,0.08),Vector3.ZERO,0,0.9)
			_rbox(head, Vector3(0,1.78,0.05),Vector3(0.06,0.58,0.06),Color(0.06,0.06,0.08),Vector3.ZERO,0,0.9)
			_sphere(head, Vector3(0,1.78,0.10),0.10,Color(1.0,0.12,0.15),Vector3.ONE,0.8)
		"base":
			_rbox(arm_l, Vector3(0,-0.62,0.26),Vector3(0.52,0.68,0.07),Color(0.62,0.42,0.24),Vector3(0,0,-5),0,0.8)
			_rbox(arm_l, Vector3(0,-0.62,0.31),Vector3(0.42,0.56,0.04),WHITE,Vector3(0,0,-5),0.1,0.85)
			_rbox(arm_l, Vector3(0,-0.30,0.34),Vector3(0.22,0.12,0.06),Color(0.65,0.68,0.72),Vector3.ZERO,0.25,0.8)
		"ponte":
			for side in [-1.0,1.0]:
				_rbox(head, Vector3(side*0.60,0.52,0),Vector3(0.20,0.46,0.46),Color(0.06,0.06,0.08),Vector3.ZERO,0,0.8)
			for i in range(9):
				var a6 := PI*float(i)/8.0
				_sphere(head, Vector3(cos(a6)*0.60,0.58+sin(a6)*0.58,0),0.075,Color(0.06,0.06,0.08))
			_rbox(head, Vector3(0.42,0.28,0.42),Vector3(0.42,0.07,0.07),Color(0.06,0.06,0.08),Vector3(0,-28,-12),0,0.9)
			_sphere(head, Vector3(0.22,0.22,0.56),0.09,Color(0.06,0.06,0.08),Vector3(1.35,0.8,0.8))
		"fecho":
			_rbox(body, Vector3(0,0.68,0.26),Vector3(0.10,0.52,0.04),Color(0.45,0.30,0.05),Vector3.ZERO,0.25,0.85)
		"escudo":
			_rbox(arm_l, Vector3(0.10,-0.62,0.34),Vector3(0.66,0.78,0.12),Color(0.78,0.82,0.88),Vector3.ZERO,0.3,0.55)
			_prism(arm_l, Vector3(0.10,-0.96,0.36),Vector3(0.58,0.34,0.12),Color(0.78,0.82,0.88),Vector3(0,0,180),0.3)
			_rbox(arm_l, Vector3(0.10,-0.66,0.44),Vector3(0.28,0.32,0.08),Color(0.55,0.60,0.68),Vector3.ZERO,0.35,0.7)
			for i in range(7):
				var a7 := PI*float(i)/6.0
				_sphere(arm_l, Vector3(0.10+cos(a7)*0.13,-0.48+sin(a7)*0.16,0.46),0.045,Color(0.55,0.60,0.68),Vector3.ONE,0.35)
			_sphere(arm_l, Vector3(0.10,-0.66,0.50),0.055,Color(0.12,0.14,0.18))

	return {"root": root, "body": body, "head": head, "arm_l": arm_l, "arm_r": arm_r, "leg_l": leg_l, "leg_r": leg_r}


# Funde todas as MeshInstance estaticas sob root, agrupadas por material.
# O visual nao muda (mesmas pecas, mesmo contorno), mas centenas de draws
# viram dezenas: e o que mantem o mundo chibi leve no PC do BrenC.
static func merge_static(root: Spatial) -> int:
	var groups := {}
	_collect_meshes(root, Transform.IDENTITY, groups, true)
	for child in root.get_children():
		root.remove_child(child)
		child.queue_free()
	var made := 0
	for key in groups.keys():
		var g: Dictionary = groups[key]
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = g["verts"]
		arrays[Mesh.ARRAY_NORMAL] = g["normals"]
		arrays[Mesh.ARRAY_TEX_UV] = g["uvs"]
		arrays[Mesh.ARRAY_INDEX] = g["indices"]
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		var inst := MeshInstance.new()
		inst.mesh = mesh
		inst.material_override = g["material"]
		root.add_child(inst)
		made += 1
	return made


static func _collect_meshes(node: Node, xform: Transform, groups: Dictionary, is_root: bool = false) -> void:
	var local := xform
	if node is Spatial and not is_root:
		local = xform * (node as Spatial).transform
	if node is MeshInstance:
		var mi := node as MeshInstance
		if mi.mesh != null and mi.visible:
			var mat: Material = mi.material_override
			if mat == null:
				mat = mi.mesh.surface_get_material(0)
			var key := str(mat.get_instance_id()) if mat != null else "none"
			if not groups.has(key):
				groups[key] = {
					"material": mat,
					"verts": PoolVector3Array(),
					"normals": PoolVector3Array(),
					"uvs": PoolVector2Array(),
					"indices": PoolIntArray(),
				}
			var g: Dictionary = groups[key]
			var verts: PoolVector3Array = g["verts"]
			var normals: PoolVector3Array = g["normals"]
			var uvs: PoolVector2Array = g["uvs"]
			var indices: PoolIntArray = g["indices"]
			var basis := local.basis
			for surf in range(mi.mesh.get_surface_count()):
				var arr := mi.mesh.surface_get_arrays(surf)
				var src_v: PoolVector3Array = arr[Mesh.ARRAY_VERTEX]
				var src_n = arr[Mesh.ARRAY_NORMAL]
				var src_uv = arr[Mesh.ARRAY_TEX_UV]
				var src_i = arr[Mesh.ARRAY_INDEX]
				var base := verts.size()
				for i in range(src_v.size()):
					verts.append(local.xform(src_v[i]))
					if src_n != null and src_n.size() == src_v.size():
						normals.append(basis.xform(src_n[i]).normalized())
					else:
						normals.append(Vector3.UP)
					if src_uv != null and src_uv.size() == src_v.size():
						uvs.append(src_uv[i])
					else:
						uvs.append(Vector2.ZERO)
				if src_i != null and src_i.size() > 0:
					for idx in src_i:
						indices.append(base + idx)
				else:
					for i in range(src_v.size()):
						indices.append(base + i)
			g["verts"] = verts
			g["normals"] = normals
			g["uvs"] = uvs
			g["indices"] = indices
			groups[key] = g
	for child in node.get_children():
		_collect_meshes(child, local, groups)
