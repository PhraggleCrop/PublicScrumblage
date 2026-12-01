extends BehaviourScript
signal connected

@onready var hitbox_damager: HitboxDamager = $"../Visuals/BulletHitbox/HitboxDamager"
@onready var after_images: CPUParticles2D = $"../Visuals/afterImages"

const DRAGON_LIGHTNING_AFTERIMAGE = preload("uid://7rbfgb8y6xla")
var hydra_image = preload("uid://cij4hf6nxr3yr")
const HELLDRAGON_AFTERIMAGE = preload("uid://daononf1j6kj1")

var dl_dmg : int = 3
var meter_gain : float = 5.0

var install : bool = false

var bounceTimer : float = 2.0

signal timer

var bounce_tick : bool = true
var bounce_tick_controller = false:
	get:
		return bounce_tick
	set(value):
		bounce_tick = value
		#print(value) 
		#critController.emit(value) # emits when aggromode is true

var default_gradient : Dictionary = {
	0.0 : Color("22aaff"),
	1.0 : Color("00cc7e00")
}

var summer_gradient : Dictionary = {
	0.0 : Color("6eadffff"),
	1.0 : Color("9af0ff00")
}

var halloween_gradient : Dictionary = {
	0.0 : Color("ff6600ff"),
	1.0 : Color("fffa9900")
}

func _ready():
	super()
	
	var gradient_chosen = default_gradient
	
	if ball.creator_ball.is_in_group("Main"):
		if ball.skin == "Summer":
			after_images.texture = hydra_image
			gradient_chosen = summer_gradient
		elif ball.skin == "Halloween":
			after_images.texture = HELLDRAGON_AFTERIMAGE
			gradient_chosen = halloween_gradient
		
		if ball.get_root_creator().is_in_group("Super"):
			gradient_chosen = default_gradient
			after_images.texture = DRAGON_LIGHTNING_AFTERIMAGE
	
	var gradient : Gradient = Gradient.new()
	gradient.offsets = gradient_chosen.keys()
	gradient.colors = gradient_chosen.values()
	
	after_images.color_ramp = gradient
	
	ball.bounce_wall.connect(bounced.unbind(1))
	await delay(0.1)
	dmg_set()

var bounce_count = 5

func dmg_set():
	dl_dmg = randf_range(1.0, 8.0)
	if install:
		dl_dmg = 8
func bounced():
	bounce_count -= 1
	if bounce_count <= 0:
		ball.set_wall_collide(false)

func hit_process(data):
	if data["ID"]!="EDragContact":
		return
	dl_dmg = randi_range(1.0, 8.0)
	if install:
		dl_dmg=8
	var attacker = data["ATTACKER"]
	var victim = data["VICTIM"]
	if victim.is_in_group("AntiInteract"):
		return
	if attacker == ball:
		StatusEffectManager.set_effect(ball.get_root_creator(),victim,"INSTASHOCK",dl_dmg)
		connected.emit(meter_gain*victim.get_value_scale(), victim)


func delete():
	ball.queue_free()
