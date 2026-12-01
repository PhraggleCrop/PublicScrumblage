extends Control

# lightning
@onready var lightning = $HBoxContainer/Lightning/Lightning
@onready var lightning_particles = $HBoxContainer/Lightning/CPUParticles2D
@onready var lightning_particles_2 = $HBoxContainer/Lightning/CPUParticles2D2

# fire
@onready var fire = $HBoxContainer/Fire/Fire
@onready var fire_particles = $HBoxContainer/Fire/CPUParticles2D

# water
@onready var water = $HBoxContainer/Water/Water
@onready var water_particles = $HBoxContainer/Water/CPUParticles2D

func activate_orb(orb_name : String):
	match orb_name:
		"Lightning":
			lightning.modulate = Color("4dff9d")
			lightning_particles.emitting = true
			lightning_particles_2.emitting = true
		"Fire":
			fire.modulate = Color("ff4d4d")
			fire_particles.emitting = true
		"Water":
			water.modulate = Color("4d8eff")
			water_particles.emitting = true

func chaos_mode():
	modulate = Color(18.892, 18.892, 18.892)
