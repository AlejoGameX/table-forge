extends Spatial

# Identidade visual definitiva do TABLE FORGE (BrenC, 2026-12-20):
# este universo e assim - chibi cabecudo, contorno preto definido estilo
# cartoon e quadrados arredondados em TUDO: personagens, casas, arvores,
# mesa da forja, cristais, chao, caminhos, cerca, postes e urbanismo.
# Vale para todo elemento novo do jogo, sem excecao de estilo.
# Assets nativos do Godot 3.5, sem download, leves para PC fraco.

const ST = preload("res://scripts/character_3d.gd")
const SF = preload("res://scripts/sprite_factory.gd")

const OUT := 0.05
const GRASS := Color(0.34, 0.68, 0.28)
const GRASS_DARK := Color(0.24, 0.54, 0.22)
const DIRT := Color(0.48, 0.33, 0.20)
const STONE := Color(0.78, 0.76, 0.72)
const STONE_DARK := Color(0.55, 0.54, 0.56)
const WOOD := Color(0.55, 0.35, 0.19)
const WOOD_DARK := Color(0.36, 0.22, 0.12)
const CREAM := Color(0.97, 0.89, 0.72)
const GOLD := Color(1.0, 0.78, 0.20)
const GREEN := Color(0.0, 0.85, 0.34)
const PURPLE := Color(0.54, 0.17, 0.89)
const GLASS := Color(0.62, 0.87, 0.96)


func _ready() -> void:
	# Esconde os sprites/fundacoes antigos: o mundo inteiro vira 3D chibi.
	var props = get_parent().get_node_or_null("Props")
	if props != null:
		for child in props.get_children():
			for node_name in ["Sprite", "Foundation", "Trunk"]:
				var n = child.get_node_or_null(node_name)
				if n != null:
					n.visible = false
	_build_ground()
	_build_urbanism()
	_build_house(Vector3(-6.5, 0, -10.5), Color(0.85, 0.32, 0.20), GREEN)
	_build_house(Vector3(7, 0, -10.5), PURPLE, GOLD)
	_build_tree(Vector3(-11, 0, -6), 1.15, GREEN)
	_build_tree(Vector3(-9, 0, 6.5), 0.95, Color(0.13, 0.62, 0.28))
	_build_tree(Vector3(10, 0, -7), 1.1, Color(0.20, 0.72, 0.32))
	_build_tree(Vector3(11, 0, 5.5), 0.9, GREEN)
	_build_decor()
	_build_clouds()
	# Interiores habitaveis das duas casinhas (30/12): ficam em z=24,
	# fora do mapa externo, e a porta da fachada teleporta pra dentro
	# (main.gd). Mesmo x da casa, cor do dono nos moveis.
	_build_interior(Vector3(-6.5, 0, 24), GREEN)
	_build_interior(Vector3(7, 0, 24), GOLD)
	# Funde o cenario estatico por material: mesmo visual, leve no PC.
	ST.merge_static(self)


func _rbox(parent: Spatial, pos: Vector3, size: Vector3, color: Color, rot: Vector3 = Vector3.ZERO, emission: float = 0.0, roundness: float = 0.6, outline: float = OUT) -> MeshInstance:
	return ST._rbox(parent, pos, size, color, rot, emission, roundness, outline)


func _sphere(parent: Spatial, pos: Vector3, radius: float, color: Color, scale_v: Vector3 = Vector3.ONE, emission: float = 0.0, outline: float = OUT) -> MeshInstance:
	return ST._sphere(parent, pos, radius, color, scale_v, emission, outline)


func _cone(parent: Spatial, pos: Vector3, top_r: float, bottom_r: float, height: float, color: Color, rot: Vector3 = Vector3.ZERO, emission: float = 0.0, outline: float = OUT) -> MeshInstance:
	return ST._cone(parent, pos, top_r, bottom_r, height, color, rot, emission, outline)


func _group(pos: Vector3) -> Spatial:
	var g := Spatial.new()
	g.translation = pos
	add_child(g)
	return g


func _build_ground() -> void:
	# Plataforma do mundo: quadradao arredondado com borda de terra,
	# grama xadrez de quadrados arredondados (textura procedural).
	var ground_mesh = get_parent().get_node_or_null("Ground/Mesh")
	if ground_mesh != null:
		ground_mesh.visible = false
	_rbox(self, Vector3(0, -0.85, 0), Vector3(31.4, 1.1, 31.4), DIRT, Vector3.ZERO, 0.0, 0.35, 0.09)
	var top := _rbox(self, Vector3(0, -0.28, 0), Vector3(30.6, 0.56, 30.6), GRASS, Vector3.ZERO, 0.0, 0.3, 0.07)
	var mat := SF.make_grass_material()
	mat.next_pass = ST._mat(GRASS, 0.0, 0.07).next_pass
	top.material_override = mat


func _slab(pos: Vector3, size: Vector3, color: Color) -> void:
	_rbox(self, pos, size, color, Vector3.ZERO, 0.0, 0.85, 0.035)


func _build_urbanism() -> void:
	# Caminhos de pedras quadradas arredondadas ligando spawn, praca da
	# forja e as duas casas. Urbanismo chibi: tudo gordinho e contornado.
	var z := 12.0
	var i := 0
	while z >= -6.4:
		var c := STONE if i % 2 == 0 else Color(0.86, 0.80, 0.70)
		_slab(Vector3(0, 0.05, z), Vector3(1.7, 0.14, 1.25), c)
		z -= 1.55
		i += 1
	var x := -6.5
	i = 0
	while x <= 7.0:
		if abs(x) > 1.2:
			var c2 := STONE if i % 2 == 0 else Color(0.86, 0.80, 0.70)
			_slab(Vector3(x, 0.05, -8), Vector3(1.25, 0.14, 1.7), c2)
		x += 1.55
		i += 1
	# Praca da forja: tapete de quadrados arredondados ao redor da mesa.
	for gx in range(-1, 2):
		for gz in range(-1, 2):
			var c3 := Color(0.72, 0.66, 0.78) if (gx + gz) % 2 == 0 else Color(0.82, 0.78, 0.86)
			_slab(Vector3(gx * 1.9, 0.04, -8 + gz * 1.9), Vector3(1.8, 0.12, 1.8), c3)
	# Cerca do bairro: postes gordinhos + trilhos arredondados no perimetro.
	for side in range(4):
		for t in [-14.0, -11.2, -8.4, -5.6, -2.8, 0.0, 2.8, 5.6, 8.4, 11.2, 14.0]:
			var pos := Vector3.ZERO
			match side:
				0: pos = Vector3(t, 0, -14.6)
				1: pos = Vector3(t, 0, 14.6)
				2: pos = Vector3(-14.6, 0, t)
				3: pos = Vector3(14.6, 0, t)
			_rbox(self, pos + Vector3(0, 0.5, 0), Vector3(0.38, 1.05, 0.38), WOOD, Vector3.ZERO, 0.0, 0.85, 0.04)
	# Postes de luz do bairro com globo redondo emissivo.
	for pos in [Vector3(-2.2, 0, 8), Vector3(2.2, 0, 1), Vector3(-2.2, 0, -5.5), Vector3(-4.5, 0, -8), Vector3(4.8, 0, -8)]:
		_rbox(self, pos + Vector3(0, 0.8, 0), Vector3(0.26, 1.7, 0.26), Color(0.20, 0.17, 0.30), Vector3.ZERO, 0.0, 0.85, 0.04)
		_sphere(self, pos + Vector3(0, 1.85, 0), 0.34, Color(1.0, 0.88, 0.45), Vector3.ONE, 0.9, 0.04)
		_cone(self, pos + Vector3(0, 2.28, 0), 0.05, 0.5, 0.35, PURPLE, Vector3.ZERO, 0.0, 0.04)
	# Placa da praca com cristalzinho.
	var sign_g := _group(Vector3(2.0, 0, -6.2))
	_rbox(sign_g, Vector3(0, 0.55, 0), Vector3(0.24, 1.15, 0.24), WOOD_DARK, Vector3.ZERO, 0.0, 0.85, 0.04)
	_rbox(sign_g, Vector3(0, 1.35, 0), Vector3(1.5, 0.62, 0.18), WOOD, Vector3(0, -18, 0), 0.0, 0.8, 0.045)
	ST._prism(sign_g, Vector3(0, 1.35, 0.16), Vector3(0.3, 0.44, 0.12), GREEN, Vector3(0, -18, 0), 0.8, 0.03)


func _build_house(pos: Vector3, roof_color: Color, accent: Color) -> void:
	# Casa chibi: baixinha e larga, telhado gigante, porta e janelas
	# enormes, tudo quadrado arredondado com contorno cartoon.
	var h := _group(pos)
	_rbox(h, Vector3(0, 0.22, 0), Vector3(5.2, 0.45, 3.4), STONE_DARK, Vector3.ZERO, 0.0, 0.7, 0.06)
	_rbox(h, Vector3(0, 1.45, 0), Vector3(4.6, 2.1, 2.9), CREAM, Vector3.ZERO, 0.0, 0.45, 0.06)
	# Vigas gordinhas nos cantos e faixa superior.
	for sx in [-2.15, 2.15]:
		_rbox(h, Vector3(sx, 1.45, 1.32), Vector3(0.42, 2.15, 0.42), WOOD, Vector3.ZERO, 0.0, 0.85, 0.045)
	_rbox(h, Vector3(0, 2.42, 1.34), Vector3(4.7, 0.4, 0.4), WOOD, Vector3.ZERO, 0.0, 0.85, 0.045)
	# Telhado gigante em duas aguas de lajes arredondadas + cumeeira.
	_rbox(h, Vector3(0, 3.35, 0.95), Vector3(5.6, 0.42, 2.6), roof_color, Vector3(32, 0, 0), 0.0, 0.8, 0.07)
	_rbox(h, Vector3(0, 3.35, -0.95), Vector3(5.6, 0.42, 2.6), roof_color.darkened(0.12), Vector3(-32, 0, 0), 0.0, 0.8, 0.07)
	_rbox(h, Vector3(0, 4.05, 0), Vector3(5.7, 0.45, 0.7), roof_color.darkened(0.25), Vector3.ZERO, 0.0, 0.9, 0.06)
	# Chamine gordinha com fumacinha redonda.
	_rbox(h, Vector3(1.55, 3.9, -0.5), Vector3(0.75, 1.5, 0.75), Color(0.72, 0.38, 0.28), Vector3.ZERO, 0.0, 0.75, 0.05)
	_rbox(h, Vector3(1.55, 4.68, -0.5), Vector3(0.95, 0.3, 0.95), WOOD_DARK, Vector3.ZERO, 0.0, 0.85, 0.045)
	_sphere(h, Vector3(1.55, 5.15, -0.5), 0.34, Color(0.97, 0.97, 1.0), Vector3.ONE, 0.0, 0.04)
	_sphere(h, Vector3(1.85, 5.5, -0.55), 0.26, Color(0.97, 0.97, 1.0), Vector3.ONE, 0.0, 0.04)
	# Porta enorme arredondada com moldura e macaneta dourada.
	_rbox(h, Vector3(0, 1.15, 1.48), Vector3(1.35, 2.0, 0.22), WOOD_DARK, Vector3.ZERO, 0.0, 0.8, 0.05)
	_rbox(h, Vector3(0, 1.12, 1.58), Vector3(1.08, 1.78, 0.18), WOOD, Vector3.ZERO, 0.0, 0.8, 0.045)
	_sphere(h, Vector3(0.36, 1.12, 1.72), 0.11, GOLD, Vector3.ONE, 0.4, 0.03)
	_rbox(h, Vector3(0, 0.16, 1.95), Vector3(1.7, 0.3, 0.8), STONE, Vector3.ZERO, 0.0, 0.85, 0.045)
	# Janelas grandes quadradas arredondadas com cruzeta e floreira.
	for sx in [-1.5, 1.5]:
		_rbox(h, Vector3(sx, 1.7, 1.48), Vector3(1.05, 1.05, 0.2), WOOD_DARK, Vector3.ZERO, 0.0, 0.8, 0.045)
		_rbox(h, Vector3(sx, 1.7, 1.56), Vector3(0.85, 0.85, 0.16), GLASS, Vector3.ZERO, 0.25, 0.8, 0.035)
		_rbox(h, Vector3(sx, 1.7, 1.66), Vector3(0.12, 0.85, 0.08), WOOD_DARK, Vector3.ZERO, 0.0, 0.9, 0.025)
		_rbox(h, Vector3(sx, 1.7, 1.66), Vector3(0.85, 0.12, 0.08), WOOD_DARK, Vector3.ZERO, 0.0, 0.9, 0.025)
		_rbox(h, Vector3(sx, 1.05, 1.62), Vector3(1.1, 0.3, 0.42), accent, Vector3.ZERO, 0.0, 0.85, 0.04)
		for fx in [-0.32, 0.0, 0.32]:
			_sphere(h, Vector3(sx + fx, 1.3, 1.66), 0.13, Color(0.95, 0.45, 0.65), Vector3.ONE, 0.0, 0.03)
	# --- Acabamento 30/12: casinha deixa de ser mequetrefe ---
	# Rodape de pedra, faixa da cor do dono e cantos traseiros.
	_rbox(h, Vector3(0, 0.52, 1.42), Vector3(4.75, 0.34, 0.34), STONE, Vector3.ZERO, 0.0, 0.8, 0.045)
	_rbox(h, Vector3(0, 2.18, 1.44), Vector3(4.72, 0.2, 0.3), accent, Vector3.ZERO, 0.25, 0.85, 0.04)
	for sx in [-2.15, 2.15]:
		_rbox(h, Vector3(sx, 1.45, -1.32), Vector3(0.42, 2.15, 0.42), WOOD, Vector3.ZERO, 0.0, 0.85, 0.045)
	# Telhas: fileiras arredondadas nas duas aguas, sem pesar (estatico fundido).
	for row in range(3):
		var rz := 1.55 - row * 0.62
		var ry := 2.98 + row * 0.36
		_rbox(h, Vector3(0, ry, rz), Vector3(5.68, 0.2, 0.34), roof_color.lightened(0.08 + row * 0.05), Vector3(32, 0, 0), 0.0, 0.9, 0.04)
		_rbox(h, Vector3(0, ry, -rz), Vector3(5.68, 0.2, 0.34), roof_color.darkened(0.04 + row * 0.05), Vector3(-32, 0, 0), 0.0, 0.9, 0.04)
	# Beiral frontal gordinho + frontao triangular simples sobre a porta.
	_rbox(h, Vector3(0, 2.72, 1.95), Vector3(5.75, 0.34, 0.55), WOOD_DARK, Vector3.ZERO, 0.0, 0.85, 0.05)
	ST._prism(h, Vector3(0, 3.02, 1.72), Vector3(1.7, 0.72, 0.34), CREAM, Vector3.ZERO, 0.0, 0.05)
	# Varandinha: toldo inclinado, dois postes e lanternas quentes.
	_rbox(h, Vector3(0, 2.32, 2.05), Vector3(2.3, 0.22, 1.15), accent, Vector3(18, 0, 0), 0.15, 0.85, 0.045)
	for sx in [-1.0, 1.0]:
		_rbox(h, Vector3(sx, 1.08, 2.42), Vector3(0.26, 2.0, 0.26), WOOD_DARK, Vector3.ZERO, 0.0, 0.85, 0.04)
		_sphere(h, Vector3(sx, 2.02, 2.42), 0.2, Color(1.0, 0.82, 0.38), Vector3.ONE, 1.0, 0.03)
	# Porta com tabuas, janelinha redonda e dobradicas douradas.
	for px in [-0.34, 0.0, 0.34]:
		_rbox(h, Vector3(px, 1.12, 1.69), Vector3(0.09, 1.7, 0.06), WOOD_DARK, Vector3.ZERO, 0.0, 0.9, 0.02)
	_sphere(h, Vector3(0, 1.72, 1.72), 0.24, GLASS, Vector3(1, 1, 0.45), 0.35, 0.03)
	for hy in [0.62, 1.58]:
		_rbox(h, Vector3(-0.52, hy, 1.7), Vector3(0.28, 0.14, 0.07), GOLD, Vector3.ZERO, 0.3, 0.9, 0.02)
	# Persianas laterais nas janelas, na cor do dono.
	for sx in [-1.5, 1.5]:
		for side in [-0.72, 0.72]:
			_rbox(h, Vector3(sx + side, 1.7, 1.52), Vector3(0.34, 1.0, 0.16), accent, Vector3.ZERO, 0.1, 0.85, 0.035)
	# Janelas laterais para a casa nao ser caixa cega de perfil.
	for sx in [-2.32, 2.32]:
		_rbox(h, Vector3(sx, 1.65, 0), Vector3(0.18, 0.95, 0.95), WOOD_DARK, Vector3.ZERO, 0.0, 0.8, 0.04)
		_rbox(h, Vector3(sx * 1.02, 1.65, 0), Vector3(0.14, 0.74, 0.74), GLASS, Vector3.ZERO, 0.25, 0.8, 0.03)
	# Entorno minimo: caminho de pedras, arbustos e flores junto a fachada.
	for i in range(3):
		_rbox(h, Vector3(0, 0.09, 2.85 + i * 0.85), Vector3(1.25 - i * 0.12, 0.16, 0.68), STONE if i % 2 == 0 else Color(0.86, 0.80, 0.70), Vector3(0, (i - 1) * 6, 0), 0.0, 0.85, 0.035)
	for bx in [-2.35, 2.35]:
		_rbox(h, Vector3(bx, 0.42, 1.85), Vector3(1.05, 0.8, 1.05), GRASS_DARK, Vector3(0, bx * 5.0, 0), 0.0, 0.72, 0.05)
		_sphere(h, Vector3(bx + 0.28, 0.9, 2.1), 0.14, Color(0.95, 0.45, 0.65), Vector3.ONE, 0.0, 0.03)
		_sphere(h, Vector3(bx - 0.3, 0.82, 2.15), 0.12, GOLD, Vector3.ONE, 0.0, 0.03)
	# Cristal da casa no topo da porta, na cor do dono.
	ST._prism(h, Vector3(0, 2.55, 1.62), Vector3(0.42, 0.62, 0.2), accent, Vector3(0, 0, 0), 0.8, 0.04)


func _build_tree(pos: Vector3, scale_f: float, leaf: Color) -> void:
	# Arvore chibi: tronco curtinho e gordinho, copa gigante de cubos
	# arredondados empilhados, frutinhas redondas.
	var t := _group(pos)
	t.scale = Vector3.ONE * scale_f
	_cone(t, Vector3(0, 0.55, 0), 0.34, 0.52, 1.15, WOOD, Vector3.ZERO, 0.0, 0.05)
	_rbox(t, Vector3(0, 0.16, 0), Vector3(1.15, 0.32, 1.15), WOOD_DARK, Vector3.ZERO, 0.0, 0.85, 0.045)
	_rbox(t, Vector3(0, 1.95, 0), Vector3(2.5, 1.9, 2.5), leaf, Vector3(0, 12, 0), 0.0, 0.62, 0.07)
	_rbox(t, Vector3(-0.75, 2.75, 0.3), Vector3(1.6, 1.4, 1.6), leaf.lightened(0.14), Vector3(0, -18, 6), 0.0, 0.65, 0.06)
	_rbox(t, Vector3(0.8, 2.85, -0.25), Vector3(1.5, 1.35, 1.5), leaf.darkened(0.08), Vector3(4, 24, -6), 0.0, 0.65, 0.06)
	_rbox(t, Vector3(0, 3.6, 0), Vector3(1.35, 1.15, 1.35), leaf.lightened(0.22), Vector3(0, 8, 0), 0.0, 0.68, 0.06)
	for p in [Vector3(-1.05, 2.2, 1.05), Vector3(0.9, 1.8, 1.1), Vector3(0.25, 3.0, 1.05), Vector3(-0.55, 3.7, 0.62)]:
		_sphere(t, p, 0.17, Color(0.92, 0.28, 0.30), Vector3.ONE, 0.15, 0.035)


func _build_decor() -> void:
	# Arbustos, flores, pedras, caixas e barris: tudo gordinho contornado.
	var bush_spots := [Vector3(-4.2, 0, -6.8), Vector3(4.6, 0, -6.6), Vector3(-12.5, 0, 1.5), Vector3(12.6, 0, -1.5), Vector3(-3.4, 0, 10.5), Vector3(5.5, 0, 9.5), Vector3(-8.5, 0, -12.6), Vector3(9.8, 0, -12.4)]
	for pos in bush_spots:
		_rbox(self, pos + Vector3(0, 0.42, 0), Vector3(1.25, 0.85, 1.25), GRASS_DARK, Vector3(0, pos.x * 7.0, 0), 0.0, 0.72, 0.05)
		_sphere(self, pos + Vector3(0.3, 0.92, 0.25), 0.14, Color(0.95, 0.45, 0.65), Vector3.ONE, 0.0, 0.03)
		_sphere(self, pos + Vector3(-0.35, 0.85, -0.2), 0.12, GOLD, Vector3.ONE, 0.0, 0.03)
	for pos in [Vector3(-6, 0, 3.5), Vector3(6.8, 0, 6), Vector3(-12, 0, -11), Vector3(12.8, 0, 11)]:
		_rbox(self, pos + Vector3(0, 0.34, 0), Vector3(0.95, 0.68, 0.85), STONE_DARK, Vector3(0, pos.z * 9.0, 0), 0.0, 0.75, 0.05)
	# Caixas e barris perto da forja.
	_rbox(self, Vector3(-2.9, 0.42, -9.6), Vector3(0.85, 0.85, 0.85), WOOD, Vector3(0, 14, 0), 0.0, 0.72, 0.05)
	_rbox(self, Vector3(-2.85, 1.22, -9.55), Vector3(0.68, 0.68, 0.68), WOOD.lightened(0.12), Vector3(0, -10, 0), 0.0, 0.72, 0.045)
	_cone(self, Vector3(3.0, 0.5, -9.7), 0.42, 0.5, 1.0, WOOD_DARK, Vector3.ZERO, 0.0, 0.05)
	_rbox(self, Vector3(3.0, 0.82, -9.7), Vector3(1.02, 0.16, 1.02), GOLD.darkened(0.25), Vector3.ZERO, 0.0, 0.9, 0.035)


func _build_clouds() -> void:
	# Nuvens de quadrados arredondados flutuando sobre o bairro.
	for data in [[Vector3(-9, 8.5, -13), 1.0], [Vector3(6, 9.5, -14), 1.25], [Vector3(12, 8.0, -4), 0.85]]:
		var pos: Vector3 = data[0]
		var s: float = data[1]
		var c := _group(pos)
		c.scale = Vector3.ONE * s
		_rbox(c, Vector3(0, 0, 0), Vector3(3.4, 1.15, 1.7), Color(0.98, 0.98, 1.0), Vector3.ZERO, 0.0, 0.85, 0.06)
		_rbox(c, Vector3(-1.15, 0.42, 0), Vector3(1.7, 1.1, 1.55), Color(0.98, 0.98, 1.0), Vector3.ZERO, 0.0, 0.85, 0.055)
		_rbox(c, Vector3(1.2, 0.35, 0), Vector3(1.55, 1.0, 1.5), Color(0.94, 0.96, 1.0), Vector3.ZERO, 0.0, 0.85, 0.055)


func _build_interior(center: Vector3, accent: Color) -> void:
	# Interior jogavel simples e autoral: sala 9 x 7.5, parede sul
	# baixinha pra camera 3/4 enxergar dentro, porta no meio dela.
	# Colisao das paredes/moveis fica no main.gd (merge_static apaga
	# filhos daqui, entao corpo fisico nao pode morar neste no).
	var g := _group(center)
	# Chao de madeira com tapete na cor do dono.
	_rbox(g, Vector3(0, -0.28, 0), Vector3(9.6, 0.56, 8.1), WOOD_DARK, Vector3.ZERO, 0.0, 0.3, 0.07)
	for i in range(5):
		_rbox(g, Vector3(0, 0.03, -3.0 + i * 1.5), Vector3(9.0, 0.12, 1.38), WOOD if i % 2 == 0 else WOOD.lightened(0.1), Vector3.ZERO, 0.0, 0.85, 0.03)
	_rbox(g, Vector3(0, 0.12, 0.4), Vector3(4.4, 0.14, 3.2), accent.darkened(0.25), Vector3.ZERO, 0.05, 0.85, 0.04)
	_rbox(g, Vector3(0, 0.17, 0.4), Vector3(3.7, 0.1, 2.5), accent, Vector3.ZERO, 0.08, 0.85, 0.035)
	# Paredes norte/leste/oeste altas, sul baixa com porta no meio.
	_rbox(g, Vector3(0, 1.6, -3.75), Vector3(9.4, 3.2, 0.5), CREAM, Vector3.ZERO, 0.0, 0.45, 0.06)
	for sx in [-4.5, 4.5]:
		_rbox(g, Vector3(sx, 1.6, 0), Vector3(0.5, 3.2, 7.5), CREAM.darkened(0.05), Vector3.ZERO, 0.0, 0.45, 0.06)
		_rbox(g, Vector3(sx, 3.05, 0), Vector3(0.62, 0.42, 7.7), WOOD, Vector3.ZERO, 0.0, 0.85, 0.045)
	_rbox(g, Vector3(0, 3.05, -3.75), Vector3(9.6, 0.42, 0.62), WOOD, Vector3.ZERO, 0.0, 0.85, 0.045)
	for sx in [-2.85, 2.85]:
		_rbox(g, Vector3(sx, 0.55, 3.75), Vector3(3.7, 1.1, 0.5), CREAM, Vector3.ZERO, 0.0, 0.45, 0.06)
	_rbox(g, Vector3(0, 1.02, 3.75), Vector3(1.35, 2.05, 0.24), WOOD_DARK, Vector3.ZERO, 0.0, 0.8, 0.05)
	_rbox(g, Vector3(0, 0.98, 3.66), Vector3(1.08, 1.82, 0.18), WOOD, Vector3.ZERO, 0.0, 0.8, 0.045)
	_sphere(g, Vector3(0.36, 0.98, 3.52), 0.11, GOLD, Vector3.ONE, 0.4, 0.03)
	ST._prism(g, Vector3(0, 2.32, 3.72), Vector3(0.42, 0.62, 0.2), accent, Vector3.ZERO, 0.8, 0.04)
	# Janela na parede norte com vidro emissivo e floreira.
	_rbox(g, Vector3(-2.4, 1.95, -3.46), Vector3(1.7, 1.5, 0.2), WOOD_DARK, Vector3.ZERO, 0.0, 0.8, 0.045)
	_rbox(g, Vector3(-2.4, 1.95, -3.38), Vector3(1.42, 1.22, 0.14), GLASS, Vector3.ZERO, 0.45, 0.8, 0.035)
	_rbox(g, Vector3(-2.4, 1.95, -3.3), Vector3(0.12, 1.22, 0.08), WOOD_DARK, Vector3.ZERO, 0.0, 0.9, 0.025)
	_rbox(g, Vector3(-2.4, 1.12, -3.32), Vector3(1.8, 0.3, 0.42), accent, Vector3.ZERO, 0.0, 0.85, 0.04)
	# Mesa de jantar com cadeiras e cristal-luminaria no centro.
	_rbox(g, Vector3(0.6, 0.82, -0.6), Vector3(2.5, 0.24, 1.5), WOOD, Vector3.ZERO, 0.0, 0.8, 0.05)
	for lx in [-0.45, 1.65]:
		for lz in [-1.15, -0.05]:
			_rbox(g, Vector3(lx, 0.4, lz), Vector3(0.26, 0.8, 0.26), WOOD_DARK, Vector3.ZERO, 0.0, 0.85, 0.04)
	for cx in [-0.1, 1.3]:
		_rbox(g, Vector3(cx, 0.48, 0.55), Vector3(0.72, 0.18, 0.72), accent, Vector3.ZERO, 0.05, 0.85, 0.04)
		_rbox(g, Vector3(cx, 0.95, 0.85), Vector3(0.72, 0.85, 0.16), WOOD, Vector3.ZERO, 0.0, 0.85, 0.04)
	ST._prism(g, Vector3(0.6, 1.32, -0.6), Vector3(0.44, 0.66, 0.3), accent, Vector3.ZERO, 0.95, 0.04)
	# Cama gordinha no canto noroeste, cobertor na cor do dono.
	_rbox(g, Vector3(-3.15, 0.42, -2.35), Vector3(2.1, 0.62, 2.5), WOOD_DARK, Vector3.ZERO, 0.0, 0.75, 0.05)
	_rbox(g, Vector3(-3.15, 0.82, -2.2), Vector3(1.9, 0.34, 2.25), Color(0.98, 0.96, 0.92), Vector3.ZERO, 0.0, 0.85, 0.045)
	_rbox(g, Vector3(-3.15, 0.9, -1.72), Vector3(1.9, 0.3, 1.35), accent, Vector3.ZERO, 0.05, 0.85, 0.045)
	_rbox(g, Vector3(-3.15, 1.02, -3.05), Vector3(1.25, 0.3, 0.62), Color(1, 1, 1), Vector3.ZERO, 0.0, 0.9, 0.04)
	_rbox(g, Vector3(-3.15, 1.15, -3.55), Vector3(2.1, 1.5, 0.24), WOOD, Vector3.ZERO, 0.0, 0.8, 0.045)
	# Estante com livros coloridos na parede leste.
	_rbox(g, Vector3(4.05, 1.35, -1.6), Vector3(0.62, 2.7, 2.4), WOOD_DARK, Vector3.ZERO, 0.0, 0.75, 0.05)
	for shelf in range(3):
		var sy := 0.72 + shelf * 0.82
		_rbox(g, Vector3(3.72, sy, -1.6), Vector3(0.14, 0.12, 2.2), WOOD, Vector3.ZERO, 0.0, 0.9, 0.025)
		for b in range(5):
			var bc: Color = [accent, GOLD, PURPLE, Color(0.92, 0.35, 0.4), GLASS][(b + shelf) % 5]
			_rbox(g, Vector3(3.7, sy + 0.32, -2.45 + b * 0.42), Vector3(0.3, 0.56, 0.32), bc, Vector3(0, 0, (b % 2) * 5 - 2), 0.05, 0.85, 0.03)
	# Fogaozinho com chamine e fogo emissivo no canto nordeste.
	_rbox(g, Vector3(3.55, 0.62, -3.0), Vector3(1.35, 1.25, 1.1), STONE_DARK, Vector3.ZERO, 0.0, 0.75, 0.05)
	_rbox(g, Vector3(3.55, 0.55, -2.42), Vector3(0.8, 0.72, 0.14), Color(0.16, 0.1, 0.08), Vector3.ZERO, 0.0, 0.85, 0.035)
	_sphere(g, Vector3(3.55, 0.52, -2.36), 0.3, Color(1.0, 0.55, 0.15), Vector3(1.15, 0.85, 0.5), 1.2, 0.03)
	_rbox(g, Vector3(3.55, 2.15, -3.25), Vector3(0.55, 1.9, 0.55), Color(0.72, 0.38, 0.28), Vector3.ZERO, 0.0, 0.75, 0.05)
	# Planta e bau nos cantos sul, sem bloquear a porta.
	_cone(g, Vector3(-3.9, 0.42, 2.9), 0.34, 0.46, 0.85, Color(0.72, 0.38, 0.28), Vector3.ZERO, 0.0, 0.045)
	_rbox(g, Vector3(-3.9, 1.25, 2.9), Vector3(1.0, 0.95, 1.0), GRASS_DARK, Vector3(0, 14, 0), 0.0, 0.72, 0.05)
	_rbox(g, Vector3(3.75, 0.45, 2.85), Vector3(1.35, 0.9, 0.95), WOOD, Vector3(0, -8, 0), 0.0, 0.75, 0.05)
	_rbox(g, Vector3(3.75, 0.98, 2.85), Vector3(1.42, 0.28, 1.0), WOOD_DARK, Vector3(0, -8, 0), 0.0, 0.8, 0.045)
	_rbox(g, Vector3(3.75, 0.72, 2.36), Vector3(0.34, 0.42, 0.12), GOLD, Vector3.ZERO, 0.35, 0.85, 0.03)
