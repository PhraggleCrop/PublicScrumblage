extends CustomDeathAnimation

var loop_death_sound: bool = false
var death_sound_timer: float = 0.1

func custom_death_play() -> void:
	EventManager.special_move(ball,null,"res://Sounds/death_boom.mp3")
	$"../Decreaser".active = false
	$"../../Visuals/Default".set_visual("Rampage")
	$"../../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox2".active = false
	$"../../Rotater/WeaponHolder/WeaponFlipper/WeaponHitbox".active = false
	SoundQueue.play("res://Balls/Bosses/Bmation/beta raor.wav", 0.75, 1.2)
	MusicManager.stop_music(0.5)
	EventManager.lock_health.emit()
	
	await HitstopManager.resume

	$"../../DeathModulation".play("death_modulation")
	ball.stat_controller.set_base_stat("Ball.velocity",0)
	ball.stat_controller.set_base_stat("Ball.ball_collide", false)
	ball.stat_controller.set_base_stat("Mood.disabled",true)
	loop_death_sound = true
	$"../../Scaler/Death".amount = 5 * ball.stat_controller.get_stat("Ball.ball_scale")
	$"../../Scaler/Death".emitting = true
	
	await get_tree().create_timer(3).timeout
	
	SoundQueue.play("res://Balls/Bosses/Bmation/beta raor.wav", 1.0)
	SoundQueue.play("res://Balls/Bosses/Bmation/boom_l.wav")
	Global.quake_trigger.emit(4.0)
	loop_death_sound = false
	$"../../Scaler/GPUParticles2D".visible = false
	$"../../Scaler/Death".visible = false
	$"../../Scaler/DeathBurst".emitting = true
	$"../../Visuals".visible = false
	$"../../Rotater".visible = false
	
	await get_tree().create_timer(2).timeout
	
	ball.queue_free()
	
func _physics_process(delta: float) -> void:
	death_sound_timer -= delta
	
	if death_sound_timer <= 0 and loop_death_sound:
		SoundQueue.play("res://Balls/Bosses/Bmation/boom_m.wav", 0.8, 0.7)
		$"../../Visuals".add_quake(1.5)
		Global.quake_trigger.emit(0.6)
		death_sound_timer = 0.12
