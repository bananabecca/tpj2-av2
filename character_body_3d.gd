extends CharacterBody3D

@export var SPEED := 5.0
@export var marcador_scene: PackedScene
@export var projetil_scene: PackedScene

var alvo_movimento: Vector3 = Vector3.ZERO
var tem_alvo := false
var marcador_instancia = null
var velocidade_atual := 1.0


func _input(event):

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var pos_3d = atirar_raio_da_camera(event.position)

		if pos_3d != null:
			alvo_movimento = pos_3d
			tem_alvo = true

			if event.double_click:
				velocidade_atual = 5.0
			else:
				velocidade_atual = 1.0

			if marcador_instancia:
				marcador_instancia.queue_free()

			marcador_instancia = marcador_scene.instantiate()
			marcador_instancia.global_position = alvo_movimento
			get_tree().current_scene.add_child(marcador_instancia)



	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		var pos_3d = atirar_raio_da_camera(event.position)
		if pos_3d != null:
			atirar(pos_3d)


func _physics_process(delta):
	if tem_alvo:
		var direcao = global_position.direction_to(alvo_movimento)
		velocity = direcao * SPEED * velocidade_atual
		look_at(alvo_movimento, Vector3.UP)
		move_and_slide()

		if global_position.distance_to(alvo_movimento) < 0.2:
			velocity = Vector3.ZERO
			tem_alvo = false

			if marcador_instancia:
				marcador_instancia.queue_free()
				marcador_instancia = null


func atirar(alvo: Vector3):
	var projetil = projetil_scene.instantiate()
	projetil.global_position = global_position
	get_tree().current_scene.add_child(projetil)


func atirar_raio_da_camera(mouse_pos: Vector2):
	var camera = get_viewport().get_camera_3d()
	var origin = camera.project_ray_origin(mouse_pos)
	var end = origin + camera.project_ray_normal(mouse_pos) * 1000

	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(origin, end)
	var result = space_state.intersect_ray(query)

	if result.is_empty():
		return null
	else:
		return result.position
