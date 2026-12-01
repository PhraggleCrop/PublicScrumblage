extends CanvasLayer
@onready var community_art: = $CommunityArt

	
var max_offset :float= 12.0   

var quake := 0.0
var original_position: Vector2


func add_quake(amount: float):
	quake = max(quake, amount)

func _physics_process(delta):
	var _offset = Vector2(randf_range(-1.0, 1.0),randf_range(-1.0, 1.0)) * max_offset*min(quake,1.5)

	offset=_offset + original_position
	quake = max(quake - delta*5, 0.0)
	



var delay = 0.85
func _ready() -> void:
	original_position=offset
	Global.quake_trigger.connect(add_quake)
	
	
	
