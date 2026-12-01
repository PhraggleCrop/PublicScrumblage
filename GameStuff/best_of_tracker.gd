extends Control
@onready var main: VSBase = $"../.."
@onready var team_2_wins: Label = $Team2Wins

@onready var team_1_wins: Label = $Team1Wins
@onready var round_tracker:RichTextLabel = $Round
@onready var animation:AnimationPlayer = $Round/AnimationPlayer
@export var scene: VSBase
var round = RoundSystem.team_1_score+RoundSystem.team_2_score+1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	visible=main.best_of!=1
	RoundSystem.score_updated.connect(score_update)
	score_update()

func score_update():
	team_1_wins.text = str(RoundSystem.team_1_score)
	team_2_wins.text = str(RoundSystem.team_2_score)
	
	await EventManager.round_set
	if round != scene.best_of:
		round_tracker.text = "[wave]ROUND "+str(RoundSystem.team_1_score+RoundSystem.team_2_score+1)+"[/wave]"
	else:
		round_tracker.text = "[wave]FINALE[/wave]"
	await get_tree().create_timer(0.5).timeout
	if round > 1:
		animation.play("move")
