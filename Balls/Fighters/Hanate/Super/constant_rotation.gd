extends Sprite2D

## How fast the rotation is
@export var rotation_speed : float = 15.0

func _physics_process(delta: float) -> void:
	if HitstopManager.hitstopped:
		return
	rotation += rotation_speed * delta
