extends Area2D

var speed: float = 5.0
func _process(delta: float) -> void:
	position.x -= speed
@export var barrel_scene: PackedScene
