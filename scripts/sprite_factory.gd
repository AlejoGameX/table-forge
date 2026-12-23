extends Reference
class_name SpriteFactory

# Fábrica procedural de pixel-art (nenhum asset externo).
# Gera imagens 32x32 / 32x48 / 64x64 com Image + fill_rect e devolve
# ImageTexture com flags=0 (filtro nearest, sem mipmaps) para ficar nítido.
# Chamadas estáticas: SF.make_player(), SF.make_grass_material(), etc.

const OUTLINE := Color( 0.07, 0.06, 0.09, 1.0 )
const SKIN := Color( 0.95, 0.77, 0.61, 1.0 )
const SKIN_DARK := Color( 0.82, 0.60, 0.44, 1.0 )
const PANTS := Color( 0.16, 0.16, 0.22, 1.0 )
const PANTS_DARK := Color( 0.10, 0.10, 0.15, 1.0 )
const SHOE := Color( 0.29, 0.18, 0.11, 1.0 )
const SHOE_DARK := Color( 0.18, 0.11, 0.07, 1.0 )
const EYE := Color( 0.10, 0.09, 0.13, 1.0 )
const WHITE := Color( 0.98, 0.98, 1.0, 1.0 )
const MOUTH := Color( 0.65, 0.27, 0.27, 1.0 )
const BLUSH := Color( 0.92, 0.58, 0.53, 1.0 )


# ---------------------------------------------------------------- utilidades

static func _new_image(w: int, h: int) -> Image:
	var img := Image.new()
	img.create( w, h, false, Image.FORMAT_RGBA8 )
	img.fill( Color( 0, 0, 0, 0 ) )
	return img


static func _rect( img: Image, x: int, y: int, w: int, h: int, color: Color ) -> void:
	img.fill_rect( Rect2( x, y, w, h ), color )


static func _px( img: Image, x: int, y: int, color: Color ) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.fill_rect( Rect2( x, y, 1, 1 ), color )


static func _ellipse( img: Image, cx: float, cy: float, rx: float, ry: float, color: Color ) -> void:
	var y0 := int( floor( cy - ry ) )
	var y1 := int( ceil( cy + ry ) )
	for y in range( y0, y1 + 1 ):
		var dy := ( float( y ) + 0.5 - cy ) / ry
		if abs( dy ) > 1.0:
			continue
		var span := int( floor( rx * sqrt( max( 0.0, 1.0 - dy * dy ) ) ) )
		for x in range( int( cx ) - span, int( cx ) + span + 1 ):
			_px( img, x, y, color )


static func _to_texture( img: Image, flags: int = 0 ) -> ImageTexture:
	var tex := ImageTexture.new()
	tex.create_from_image( img, flags )
	return tex


# ---------------------------------------------------------------- personagens

static func _character( shirt: Color, shirt_dark: Color, hair: Color ) -> ImageTexture:
	var img := _new_image( 32, 48 )

	# Cabeça / cabelo (bloco com contorno)
	_rect( img, 8, 2, 16, 20, OUTLINE )
	_rect( img, 9, 3, 14, 18, hair )
	_rect( img, 11, 4, 5, 2, hair.lightened( 0.16 ) ) # brilho do cabelo

	# Rosto
	_rect( img, 10, 11, 12, 10, SKIN )
	_rect( img, 10, 11, 12, 1, SKIN_DARK )
	_rect( img, 9, 13, 1, 6, hair )
	_rect( img, 22, 13, 1, 6, hair )

	# Franja
	_rect( img, 10, 9, 12, 2, hair )
	_rect( img, 11, 11, 3, 1, hair )
	_rect( img, 16, 11, 2, 1, hair )
	_rect( img, 20, 11, 2, 1, hair )

	# Olhos + bochechas + boca
	_rect( img, 12, 14, 2, 3, EYE )
	_rect( img, 18, 14, 2, 3, EYE )
	_px( img, 12, 14, WHITE )
	_px( img, 18, 14, WHITE )
	_rect( img, 11, 17, 2, 1, BLUSH )
	_rect( img, 19, 17, 2, 1, BLUSH )
	_rect( img, 15, 19, 2, 1, MOUTH )
	_px( img, 14, 19, MOUTH )
	_px( img, 17, 19, MOUTH )

	# Pescoço
	_rect( img, 15, 21, 2, 2, SKIN_DARK )

	# Tronco / camisa
	_rect( img, 9, 21, 14, 12, OUTLINE )
	_rect( img, 10, 22, 12, 9, shirt )
	_rect( img, 10, 22, 2, 9, shirt_dark )
	_rect( img, 12, 23, 3, 2, shirt.lightened( 0.28 ) )

	# Mangas e braços
	_rect( img, 6, 23, 3, 10, OUTLINE )
	_rect( img, 7, 24, 2, 4, shirt )
	_rect( img, 7, 28, 2, 4, SKIN )
	_rect( img, 7, 31, 2, 2, SKIN_DARK )
	_rect( img, 23, 23, 3, 10, OUTLINE )
	_rect( img, 23, 24, 2, 4, shirt )
	_rect( img, 23, 28, 2, 4, SKIN )
	_rect( img, 23, 31, 2, 2, SKIN_DARK )

	# Cinto
	_rect( img, 10, 31, 12, 2, Color( 0.23, 0.16, 0.12, 1 ) )
	_px( img, 15, 31, Color( 0.86, 0.72, 0.32, 1 ) )

	# Perna / calça
	_rect( img, 9, 32, 14, 12, PANTS_DARK )
	_rect( img, 11, 33, 4, 9, PANTS )
	_rect( img, 18, 33, 4, 9, PANTS )
	_rect( img, 15, 35, 2, 7, Color( 0, 0, 0, 0 ) )
	_rect( img, 11, 33, 1, 9, PANTS_DARK )

	# Sapatos
	_rect( img, 9, 42, 7, 5, OUTLINE )
	_rect( img, 10, 43, 5, 3, SHOE )
	_rect( img, 10, 46, 5, 1, SHOE_DARK )
	_rect( img, 17, 42, 7, 5, OUTLINE )
	_rect( img, 18, 43, 5, 3, SHOE )
	_rect( img, 18, 46, 5, 1, SHOE_DARK )

	return _to_texture( img, 0 )


static func make_player() -> ImageTexture:
	return _character( Color( 0.0, 1.0, 0.4, 1 ), Color( 0.0, 0.66, 0.26, 1 ), Color( 0.15, 0.11, 0.09, 1 ) )


static func make_npc() -> ImageTexture:
	return _character( Color( 0.54, 0.17, 0.89, 1 ), Color( 0.34, 0.08, 0.60, 1 ), Color( 0.45, 0.24, 0.10, 1 ) )


# ---------------------------------------------------------------- cenário

static func make_tree() -> ImageTexture:
	var img := _new_image( 32, 48 )
	var bark := Color( 0.42, 0.26, 0.13, 1 )
	var bark_dark := Color( 0.27, 0.16, 0.08, 1 )
	var bark_light := Color( 0.55, 0.36, 0.19, 1 )
	var leaf_dark := Color( 0.05, 0.23, 0.11, 1 )
	var leaf := Color( 0.13, 0.52, 0.22, 1 )
	var leaf_mid := Color( 0.19, 0.64, 0.28, 1 )
	var leaf_light := Color( 0.33, 0.78, 0.38, 1 )

	# Tronco
	_rect( img, 12, 28, 8, 20, OUTLINE )
	_rect( img, 13, 29, 6, 19, bark )
	_rect( img, 14, 31, 1, 12, bark_dark )
	_rect( img, 17, 33, 1, 9, bark_light )
	_rect( img, 12, 44, 4, 2, bark_dark )
	_rect( img, 19, 40, 2, 3, bark_dark )

	# Copa em camadas
	_ellipse( img, 16.0, 19.0, 15.5, 14.0, OUTLINE )
	_ellipse( img, 16.0, 19.0, 14.0, 12.5, leaf_dark )
	_ellipse( img, 15.0, 18.0, 12.0, 11.0, leaf )
	_ellipse( img, 12.0, 15.0, 7.5, 6.5, leaf_mid )
	_ellipse( img, 20.0, 22.0, 6.0, 5.5, leaf_mid )
	_ellipse( img, 11.0, 14.0, 4.0, 3.5, leaf_light )
	_ellipse( img, 18.0, 23.0, 3.5, 2.5, leaf_light )

	# Pontinhos de folha
	_px( img, 23, 13, leaf_light )
	_px( img, 25, 17, leaf_light )
	_px( img, 8, 20, leaf_light )
	_px( img, 14, 8, leaf_light )
	_px( img, 6, 14, leaf_mid )
	_px( img, 27, 22, leaf_dark )

	return _to_texture( img, 0 )


static func make_house() -> ImageTexture:
	var img := _new_image( 64, 64 )
	var wall := Color( 0.91, 0.83, 0.66, 1 )
	var wall_dark := Color( 0.78, 0.68, 0.50, 1 )
	var beam := Color( 0.35, 0.22, 0.12, 1 )
	var beam_dark := Color( 0.22, 0.13, 0.07, 1 )
	var roof := Color( 0.66, 0.27, 0.14, 1 )
	var roof_dark := Color( 0.48, 0.17, 0.09, 1 )
	var glass := Color( 0.55, 0.82, 0.93, 1 )
	var stone := Color( 0.50, 0.49, 0.47, 1 )

	# Telhado escalonado (triângulo com contorno)
	for y in range( 1, 29 ):
		var t := float( y - 1 ) / 27.0
		var half := int( 1.0 + t * 29.0 )
		_rect( img, 32 - half - 2, y, half * 2 + 4, 1, OUTLINE )
		_rect( img, 32 - half, y, half * 2 + 1, 1, roof )
		if y % 5 == 0:
			_rect( img, 32 - half + 2, y, half * 2 - 3, 1, roof_dark )

	# Chaminé
	_rect( img, 44, 5, 9, 17, OUTLINE )
	_rect( img, 45, 6, 7, 15, Color( 0.55, 0.30, 0.20, 1 ) )
	_rect( img, 44, 5, 9, 2, beam_dark )
	_rect( img, 47, 10, 2, 6, roof_dark )

	# Parede
	_rect( img, 5, 27, 54, 34, OUTLINE )
	_rect( img, 7, 29, 50, 30, wall )
	_rect( img, 7, 29, 50, 2, wall_dark )

	# Vigas de madeira
	_rect( img, 9, 30, 3, 29, beam )
	_rect( img, 30, 30, 3, 29, beam )
	_rect( img, 51, 30, 3, 29, beam )
	_rect( img, 7, 54, 50, 3, beam_dark )
	_rect( img, 9, 30, 1, 29, beam_dark )

	# Janelas
	_rect( img, 14, 36, 12, 11, beam_dark )
	_rect( img, 15, 37, 10, 9, glass )
	_rect( img, 19, 37, 1, 9, beam_dark )
	_rect( img, 15, 41, 10, 1, beam_dark )
	_px( img, 17, 38, WHITE )
	_rect( img, 40, 36, 12, 11, beam_dark )
	_rect( img, 41, 37, 10, 9, glass )
	_rect( img, 45, 37, 1, 9, beam_dark )
	_rect( img, 41, 41, 10, 1, beam_dark )
	_px( img, 43, 38, WHITE )

	# Porta
	_rect( img, 25, 42, 15, 18, beam_dark )
	_rect( img, 27, 44, 11, 16, Color( 0.44, 0.26, 0.13, 1 ) )
	_rect( img, 31, 44, 1, 16, beam_dark )
	_rect( img, 35, 44, 1, 16, beam_dark )
	_px( img, 36, 52, Color( 0.90, 0.75, 0.32, 1 ) )
	_px( img, 36, 53, Color( 0.75, 0.58, 0.22, 1 ) )

	# Degrau / fundação
	_rect( img, 23, 58, 19, 3, OUTLINE )
	_rect( img, 24, 58, 17, 2, stone )
	_rect( img, 5, 59, 54, 2, OUTLINE )
	_rect( img, 4, 61, 56, 2, Color( 0.36, 0.35, 0.33, 1 ) )

	return _to_texture( img, 0 )


static func make_grass() -> ImageTexture:
	# Identidade TABLE FORGE: grama de quadrados arredondados com contorno,
	# igual a todo o universo chibi cartoon. Tile 128, 4x4 quadrados.
	var img := _new_image( 128, 128 )
	var g1 := Color( 0.34, 0.68, 0.28, 1 )
	var g2 := Color( 0.40, 0.74, 0.31, 1 )
	var edge := Color( 0.16, 0.42, 0.18, 1 )
	var light := Color( 0.55, 0.85, 0.40, 1 )
	img.fill( edge )
	for cy in range( 4 ):
		for cx in range( 4 ):
			var c := g1 if ( cx + cy ) % 2 == 0 else g2
			var ox := cx * 32
			var oy := cy * 32
			for y in range( 32 ):
				for x in range( 32 ):
					var dx: float = max( abs( float( x ) - 15.5 ) - 10.5, 0.0 )
					var dy: float = max( abs( float( y ) - 15.5 ) - 10.5, 0.0 )
					if dx * dx + dy * dy <= 20.0:
						_px( img, ox + x, oy + y, c )
			# Brilho no canto do quadrado e tufinho
			_ellipse( img, ox + 10.0, oy + 9.0, 5.0, 3.0, light )
			_px( img, ox + 21, oy + 22, light )
			_px( img, ox + 22, oy + 21, light )
	return _to_texture( img, Texture.FLAG_REPEAT )


static func make_shadow() -> ImageTexture:
	var img := _new_image( 32, 16 )
	for y in range( 16 ):
		for x in range( 32 ):
			var dx := ( float( x ) + 0.5 - 16.0 ) / 15.5
			var dy := ( float( y ) + 0.5 - 8.0 ) / 7.5
			var d2 := dx * dx + dy * dy
			if d2 <= 1.0:
				var a := 0.55 * ( 1.0 - d2 * 0.75 )
				_px( img, x, y, Color( 0, 0, 0, a ) )
	return _to_texture( img, 0 )


static func make_soft_dot() -> ImageTexture:
	var img := _new_image( 8, 8 )
	for y in range( 8 ):
		for x in range( 8 ):
			var dx := ( float( x ) + 0.5 - 4.0 ) / 4.0
			var dy := ( float( y ) + 0.5 - 4.0 ) / 4.0
			var d := sqrt( dx * dx + dy * dy )
			var a := clamp( 1.0 - d, 0.0, 1.0 )
			a = a * a
			_px( img, x, y, Color( 1, 1, 1, a ) )
	return _to_texture( img, 0 )


# ---------------------------------------------------------------- materiais

static func make_grass_material() -> SpatialMaterial:
	var mat := SpatialMaterial.new()
	mat.albedo_texture = make_grass()
	mat.uv1_scale = Vector3( 5, 5, 1 )
	mat.uv1_triplanar = false
	mat.roughness = 1.0
	mat.metallic = 0.0
	mat.metallic_specular = 0.0
	return mat


static func make_particle_mesh( size: float, tint: Color, additive: bool ) -> QuadMesh:
	var mesh := QuadMesh.new()
	mesh.size = Vector2( size, size )
	var mat := SpatialMaterial.new()
	mat.albedo_texture = make_soft_dot()
	mat.albedo_color = tint
	mat.flags_unshaded = true
	mat.flags_transparent = true
	mat.vertex_color_use_as_albedo = true
	mat.params_billboard_mode = SpatialMaterial.BILLBOARD_PARTICLES
	mat.params_blend_mode = SpatialMaterial.BLEND_MODE_ADD if additive else SpatialMaterial.BLEND_MODE_MIX
	mat.params_cull_mode = SpatialMaterial.CULL_DISABLED
	mesh.material = mat
	return mesh
