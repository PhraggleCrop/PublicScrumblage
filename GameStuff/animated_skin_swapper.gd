extends Sprite2D
var looper = 0.0

## Built off the script uses for the flames.

@export var ball:BallBodyBase

## If the visual is locked in the animationplayer won't play anims that change it
## Mostly use for sprites that don't switch to hurtsprite when taking damage
## Does nothing on hurt sprites
@export var locked_visual:bool=false
## Pair skin name, with texture to swap
## Default is universal
@export var dict_skin:Dictionary[String,Texture]={}

## The Animated Team Color sprite here
@export var animated_team_color : Sprite2D

## This controls wether or not it plays.
var active_controller : bool = true
@export var active : bool = true:
	get:
		return active_controller
	set(value):
		active_controller = value
		#print(value) 
		pause_team_color.emit(value) # emits when aggromode is true

## Controls what the sprite animates on, every 2, or 3 frames for example.
@export var animate_on : int = 3

## Emits when this sprite's active switches on or off
signal pause_team_color

func _ready() -> void:
	dict_skin["Default"]=texture
	pause_team_color.connect(switch_team_color)
	ball.set_skin.connect(set_visual)
	
	if animated_team_color:
		animated_team_color.active = active
		animated_team_color.animate_on = animate_on

func switch_team_color(switch : bool):
	if animated_team_color:
		animated_team_color.active = switch

func set_visual():
	texture=dict_skin.get(ball.skin,dict_skin["Default"])

func _process(delta):
	if active:
		looper += delta

	if looper >= float(animate_on) / 30.0:
		looper -= float(animate_on) / 30.0

		if frame >= hframes * vframes-1:
			frame = 0
		else:
			
			frame += 1
