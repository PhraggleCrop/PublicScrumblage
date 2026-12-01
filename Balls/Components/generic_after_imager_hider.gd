extends "res://Balls/Components/after_imager.gd"

@export var skin_name:String = "Christmas"
var skin_active:bool

func _ready() -> void:
	EventManager.round_set.connect(set_visual)
	if ball:
		ball.set_skin.connect(set_visual)

func set_visual():
	if ball:
		skin_active=skin_name==ball.skin
	else:
		skin_active=skin_name==Global.skin_mode

func _process(delta: float) -> void:
	if !skin_active:
		return
	super(delta)
