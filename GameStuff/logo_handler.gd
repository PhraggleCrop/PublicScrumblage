extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	match Global.skin_mode:
		'Halloween':
			%Halloween.visible=true
			%Logo.visible=false
		
