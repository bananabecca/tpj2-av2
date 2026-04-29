extends CharacterBody3D

@export var speed = 20.0

func _physics_process(delta):
	velocity = -transform.basis.z * speed
	move_and_slide()
