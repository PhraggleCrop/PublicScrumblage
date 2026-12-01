extends Line2D
@onready var marker: Marker2D = $"../../Marker"
var queue : Array
@export var MAX_LENGTH : int

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	var fps_mult = Engine.get_frames_per_second() / 60
	if HitstopManager.hitstopped: return
	var pos = marker.global_position
	queue.push_front(pos)
	if queue.size() > MAX_LENGTH:
		queue.pop_back()
	clear_points()
	for point in queue:
		add_point(point)
