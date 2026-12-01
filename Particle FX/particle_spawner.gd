extends Node

func _spawn_particle_effect(particle_effect:PackedScene, pos:Vector2, dir = Vector2.RIGHT, color = Color("ffffff"), particle_type : String = ""):
	
	var particle = particle_effect.instantiate()
	call_deferred("add_child", particle)
	
	for child in particle.get_children():
		if child is CPUParticles2D or child is GPUParticles2D:
			child.z_as_relative = false
			child.modulate = color
		if particle_type == "" or child.name == particle_type:
			child.emitting = true
			child.finished.connect(particle.queue_free, CONNECT_ONE_SHOT)

	particle.global_position = pos
	particle.rotation = dir.angle()
	return particle
