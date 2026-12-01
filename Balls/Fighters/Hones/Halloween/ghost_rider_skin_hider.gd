extends "res://GameStuff/generic_skin_hider.gd"

@export var cpu_particles_array : Array[CPUParticles2D] = []

func set_visual():
	super()
	set_particles(visible)

func set_particles(p_visible : bool):
	if cpu_particles_array.size() > 0:
		for p in cpu_particles_array:
			p.emitting = p_visible
