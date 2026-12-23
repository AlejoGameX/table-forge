extends Sprite3D

# Aplica a textura procedural correta em árvores/casas.
# A textura é gerada em runtime, sem assets externos.

const SF = preload( "res://scripts/sprite_factory.gd" )

export(String, "tree", "house") var kind := "tree"


func _ready() -> void:
	if kind == "house":
		texture = SF.make_house()
	else:
		texture = SF.make_tree()
