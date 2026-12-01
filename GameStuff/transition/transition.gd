extends CanvasLayer

signal transitionFinished

@onready var animPlayer : AnimationPlayer = $AnimationPlayer
var isTransitioning = false
	
func changeScene(scene : String, playBackward : bool) -> void:
	isTransitioning = true
	animPlayer.play("smear")
	await(animPlayer.animation_finished)
	#print('transition')
	
	get_tree().change_scene_to_file(scene)
	
	if (playBackward):
		animPlayer.play_backwards("smear")
		await animPlayer.animation_finished
		transitionFinished.emit()
	else:
		return

	isTransitioning = false

func play_transition(playBackward : bool) -> void:
	isTransitioning = true
	animPlayer.play("smear")
	await(animPlayer.animation_finished)
	#print('transition')
	await get_tree().create_timer(1).timeout
	transitionFinished.emit()
	if (playBackward):
		animPlayer.play_backwards("smear")
		await animPlayer.animation_finished
	else:
		return

	isTransitioning = false
