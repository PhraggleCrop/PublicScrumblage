extends TextureProgressBar

@onready var metermanager = $"../../../../../../MeterManager"

func _physics_process(delta: float) -> void:
	value = metermanager.meter
