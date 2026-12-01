extends BehaviourScript
@onready var animation = $"../AnimationPlayer"
@onready var levi = $"../Sprite2D"
@onready var audio = $"../Audio"
#func _ready():
	#check_the_fit()

func delete():
	ball.queue_free()

#func check_the_fit():
	#match ball.skin:
		#"OCWA":
			#audio.stream = load("res://Balls/Fighters/Annie/SFX/truckkunSummoned.ogg")

func shakes_in_my_boots():
	for i in 5:
		Global.quake_trigger.emit(2)
		await delay(0.25)
