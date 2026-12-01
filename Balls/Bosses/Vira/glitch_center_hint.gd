extends TextureRect

@export var ball: BallBodyBase
@export var grow_time: float = 1.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	ball.get_node("ViraScript").phase_2.connect(grow_area.bind(7.5, 3.0), CONNECT_ONE_SHOT)
	await get_tree().process_frame
	var arena = ball.get_parent()
	var bg = arena.find_child("StageBackground")
	if bg:
		bg.material = load("res://Balls/Bosses/Vira/glitch_arena_res.tres")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if ball:
		var global_center: Vector2 = global_position
		var rel_ball_pos: Vector2 = ball.global_position - global_center
		
		material.set_shader_parameter("center", Vector2(rel_ball_pos.x/size.x , rel_ball_pos.y/size.y))
	
func grow_area(time: float,max_size: float):
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN)
	tween.tween_property(material, "shader_parameter/radius", max_size, time)
