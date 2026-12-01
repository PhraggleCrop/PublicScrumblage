extends CustomDeathAnimation

func custom_death_play() -> void:
	EventManager.special_move(ball,null,"res://Sounds/death_boom.mp3")
	$"../../Visuals/Default".set_visual("Death")
	MusicManager.stop_music()
	ball.add_to_group("AntiStatus")
	ball.add_to_group("AntiGrapple")
	SoundQueue.play("res://Balls/Bosses/Vira/viraSFX/VIRA_DEATH.wav",1,0.7)
	$"../../DyingRumble".playing = true
	ball.stat_controller.set_base_stat("CounterSlash.active",false)
	ball.behaviour_script.scythe_1.visible = false
	Global.quake_trigger.emit(1)
	EventManager.special_move(ball,null,"res://Sounds/death_boom.mp3")
	await HitstopManager.resume
	EventManager.lock_health.emit()
	ball.stat_controller.set_base_stat("Ball.velocity",0)
	ball.stat_controller.set_base_stat("Ball.ball_collide", false)
	ball.stat_controller.set_base_stat("Mood.disabled",true)
	ball.behaviour_script.no_weapon()
	$"../../DeathAnim/DeathAnim".play("death")

func _physics_process(delta: float) -> void:
	if dying:
		var hue = fmod(Time.get_ticks_msec() / 200.0 * 0.25, 1.0)
		$"../../Visuals/Default".modulate = Color.from_hsv(hue, 1.0, 1.0)
		$"../../Visuals/Hurt".modulate = Color.from_hsv(hue, 1.0, 1.0)
		$"../../Visuals/BunnyEars".modulate = Color.from_hsv(hue, 1.0, 1.0)
