extends BehaviourScript

@export var travel_speed: float = 1.6
@onready var hit_gain: Node = $HitGain
@onready var rotater = $"../Rotater"
var reverse_path = false
	
func reverse():
	reverse_path = true
	%PathFollow2D.progress_ratio = 0.90

func size_increase() -> void:
	$"../Rotater/CutterPath/PathFollow2D/Sprite2D".scale = Vector2(0.4, 0.4)
	$"../Rotater/CutterPath/PathFollow2D/Scaler/CutterHitbox/CollisionShape2D".shape.radius = 66.0
	
func _physics_process(delta: float) -> void:
	var dmg_mod = min(1, 1 - (abs(0.5 - %PathFollow2D.progress_ratio) if !reverse else abs(-0.5 + %PathFollow2D.progress_ratio)))
	
	sc.set_base_stat("Cutters.damage", (6 * dmg_mod))
	if HitstopManager.hitstopped:
		return
	if !reverse_path:
		%PathFollow2D.progress_ratio += travel_speed * delta
	
		if %PathFollow2D.progress_ratio >= 0.90:
			delete()
	else:
		%PathFollow2D.progress_ratio += -travel_speed * delta
	
		if %PathFollow2D.progress_ratio <= 0.1:
			delete()

var slash_res = load("res://Balls/Fighters/Hanate/Particles/Slash.tscn")
func hit_process(data:Dictionary):
	var attacker = data["ATTACKER"]
	var victim = data["VICTIM"]
	
	if attacker == ball:
		ParticleSpawner._spawn_particle_effect(slash_res, victim.global_position)
	
var vanish_res = load("res://Balls/Fighters/Hanate/Particles/CutterVanish.tscn")
func delete():
	await get_tree().process_frame
	ParticleSpawner._spawn_particle_effect(vanish_res, $"../Rotater/CutterPath/PathFollow2D/Sprite2D".global_position)
	SoundQueue.play("uid://xmck4kbkv6dx", 1.0, 3)
	ball.queue_free()
