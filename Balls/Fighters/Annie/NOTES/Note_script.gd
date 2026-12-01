extends BehaviourScript
@onready var note_node = $".."
@onready var hit_processor = $"../HitProcessor"
@onready var animation = $"../AnimationPlayer"
@onready var hitbox_damager = $"../NoteHitbox/FireballHitProjectile"

@onready var particle1 = $"../CPUParticles2D"
@onready var particle2 = $"../CPUParticles2D2"
@onready var particle3 = $"../CPUParticles2D3"

var annie = load("uid://c14gr1kww0tl3")

func _ready():
	super()
	match [1,2].pick_random():
		1:
			%Note1.visible = true
			%Note2.visible = false
		2:
			%Note1.visible = false
			%Note2.visible = true
	
	ball.bounce_wall.connect(bounced.unbind(1))
	if ball.skin == "Filler":
		%Note1.scale = Vector2(0.669,0.669)
		%Note2.scale = Vector2(0.669,0.669)
	#print(bounce_count, " Ready")
	
# Bounce count is set to 5. When it hits a wall or a ball (excluding Annie or Leviathan), the counter goes down.
var bounce_count=5

func bounced():
	bounce_count=max(0,bounce_count-1)
	%BounceCount.text = str(bounce_count)
	#print(bounce_count)
	if bounce_count <= 0:
		sc.set_base_stat("HitboxDamagerNote.crit_chance", 1.0)
		sc.set_base_stat("HitboxDamagerNote.crit_multiplier", 1.0)
		# When the counter reaches 0, it Echoes.
		echo()
	
var echoing:bool=false
func echo():
	if echoing:
		return
		
	echoing=true
	await delay(0.15)
	%NoteHitbox.ignore_tick.clear()
	%BounceCount.visible=false
	#It freezes in place while the animation plays. After the animation is finished, delete.
	SoundQueue.play("res://Balls/Fighters/Annie/SFX/gong.ogg", 1.0, 0.2)
	sc.set_base_stat("Ball.freeze", true)
	animation.play("boom")
	
	await animation.animation_finished
	delete()

func hit_process(data):
	var attacker=data["ATTACKER"]
	var victim = data["VICTIM"]
	var id = data["ID"]
	if attacker==ball:
		if bounce_count != 0:
			SoundQueue.play("res://Balls/Fighters/Annie/SFX/peghit_low.ogg",1.0 , 0.3)
		bounced()
		if data["CRIT"] and echoing:
			creator_script.echo_hit(victim.get_value_scale())
			StatusEffectManager.set_effect(ball.creator_ball,victim,"SLEEPING",1.2)
	

func delete():
	ball.queue_free()
