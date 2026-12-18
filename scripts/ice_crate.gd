extends RigidBody2D

func _ready() -> void:
	lock_rotation = true
	mass = 1.6
	linear_damp = 0.8
	var mat := PhysicsMaterial.new()
	mat.friction = 0.08
	mat.bounce = 0.0
	physics_material_override = mat
