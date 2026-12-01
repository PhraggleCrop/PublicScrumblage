extends Line2D
@export var target: Marker2D
var queue : Array
@export var MAX_LENGTH : int

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped: return
	var pos = target.global_position
	queue.push_front(pos)
	if queue.size() > MAX_LENGTH:
		queue.pop_back()
	clear_points()
	for point in queue:
		add_point(point)
