extends CanvasLayer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	%Winner.visible=false
	Global.winner_bar.connect(winner_display)


func winner_display(winner):
	if !RoundSystem.win_con_met() && (Global.game_mode == Global.GAME_MODES.ONEVONE || Global.game_mode == Global.GAME_MODES.DUO):
		return
	$Winner.visible = true
	$Winner.color = Color("00000000")
	$Winner/Label.modulate.a = 0.0
	
	
	Global.credit_scroller.emit()
	if winner == null:
		$Winner/TieImages.visible = true
		$Winner/TieImages/AnimationPlayer.play("Slide")
	else:
		$Winner/WinnerImages.visible = true
		$Winner/WinnerImages/AnimationPlayer.play("Slide")
