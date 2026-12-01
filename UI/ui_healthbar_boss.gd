extends Control
@export var ball_stat_display:Node
@export var health_manager:HealthManager
@export var ignore_health_manager_for_health:bool=false

var frail_amount: float = 0.0
@onready var healthbar: TextureProgressBar = $Healthbar
@onready var frailbar: TextureProgressBar = $Frail
@onready var health_chaser: TextureProgressBar = $HealthChaser
@onready var overhealth: TextureProgressBar = $Overhealth
@onready var health_label:Node= $Healthbar/HealthThing/HealthLabel
@onready var armor: TextureProgressBar = $Armor
@onready var hurt_anim: AnimationPlayer = $Healthbar/HealthThing/AnimationPlayer

var original_position: Vector2

func _ready() -> void:
	await get_tree().process_frame
	if ball_stat_display and !ignore_health_manager_for_health:
		health_manager=ball_stat_display.health_manager
	if health_manager:
		health_manager.armor_changed.connect(_update_bars.unbind(1))
		health_manager.overhealth_changed.connect(_update_bars.unbind(1))
		health_manager.health_changed.connect(health_changed)
		health_changed(health_manager.health)
	original_position = health_label.position

func disconnect_health_manager():
	health_manager.armor_changed.disconnect(_update_bars)
	health_manager.overhealth_changed.disconnect(_update_bars)
	health_manager.health_changed.disconnect(health_changed)
	health_manager=null
	

func health_changed(health):
	
	health = floor(health * 10.0) / 10.0
	if health == floor(health):
		health = int(health)
	
	add_quake(0.75)
	hurt_anim.play("RESET")
	hurt_anim.play("HurtFlash")
	health_label.text = str(health)
	_update_bars()
	
func _update_bars():
	## max_value of healthbar
	## effectively where we sit at
	var current_size = health_manager.health + health_manager.overhealth + health_manager.armor * 5
	## By dividing current size by max_health
	var scaled = current_size / health_manager.max_health
	
	var display_max = max(current_size,health_manager.max_health)
	
	armor.max_value = display_max
	healthbar.max_value = display_max
	frailbar.max_value = display_max
	health_chaser.max_value = display_max
	overhealth.max_value = display_max
	
	
	var overhealth_val = health_manager.overhealth
	
	var sub_frail = frail_amount
	var display_overhealth = overhealth_val
	var display_health = health_manager.health
	var display_armor = health_manager.armor
	
	if sub_frail>0.0:
		## Lower overhealth by frail value
		## If it's positive, then we ussed up subfrail
		## If negative, we have leftovers
		display_overhealth -= sub_frail
		if display_overhealth>0:
			sub_frail=0.0
		else:
			sub_frail=abs(display_overhealth)
			display_overhealth=0.0
			
	plate_manager.plate_display(display_armor)
	
	if sub_frail>0.0 and display_armor>0:
		display_armor-=1
		sub_frail=0.0
	
	
	if sub_frail>0.0:
		display_health-=sub_frail
	
	display_armor *= 5
	armor.value = display_health+display_armor
	healthbar.value = display_health
	overhealth.value = display_health +display_armor+ display_overhealth

	frailbar.value =  health_manager.health + overhealth_val + display_armor
	
@onready var plate_manager: Control = $PlateManager


func health_setted():
	var display_max = health_manager.max_health + max(health_manager.overhealth, 0.0)
	healthbar.max_value = display_max
	frailbar.max_value = display_max
	health_chaser.max_value = display_max
	overhealth.max_value = display_max
	health_chaser.value = display_max

func _update_bar_color():
	if not health_manager:return
	if not health_manager.hitprocessor.immune:
		healthbar.tint_progress = Color("00b88a")

var quake := 0.0
var quake_offset := Vector2.ZERO
var max_offset :float= 12.0  
	
func _process(delta):
	if not health_manager:return
	var target = healthbar.value
	health_chaser.value = max(target, health_chaser.value - 0.15)
	if !ball_stat_display:
		return
	if health_manager.hitprocessor.immune:
		var hue = fmod(Time.get_ticks_msec() / 300.0 * 0.25, 1.0)
		healthbar.tint_progress = Color.from_hsv(hue, 0.85, 1.0)
		
	health_label.position = original_position + quake_offset

func _physics_process(delta):
	if quake <= 0.0:
		quake_offset = Vector2.ZERO
		return
	quake_offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * max_offset * min(quake, 1.5)
	quake = max(quake - delta * 10, 0.0)
	
func add_quake(amount: float):
	quake = max(quake, amount)
	
## EVERYTHING UNDER HERE IS SPECIFIC SPECIAL VISUAL EFFECTS FOR STATUS
func purple_bar(value):
	if value == -1:
		frail_amount = 0.0
	else:
		frail_amount = value
	if health_manager:
		_update_bars()
