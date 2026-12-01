extends "res://Balls/Effects/Combo/status_combo.gd"
@onready var rank_sss = $RankRoot/Holder/RankSSS
@onready var rank_ss = $RankRoot/Holder/RankSS

func _ready() -> void:
	max_level=7
	super()
func rank_up_sound():
	
	if sound_name_list[current_rank]<5:
		return
	sound_name_list[current_rank]=0.0
	match current_rank:
		1:
			SoundQueue.play("res://Balls/Effects/Combo/demonic.mp3")
			PopUpManager.pop_text("DEMONIC",baller.global_position)
		2:
			SoundQueue.play("res://Balls/Effects/Combo/cathartic.mp3")
			PopUpManager.pop_text("CATHARTIC",baller.global_position)
		3:
			SoundQueue.play("res://Balls/Effects/Combo/BLOODY.mp3")
			PopUpManager.pop_text("BLOODY!",baller.global_position)
		4:
			SoundQueue.play("res://Balls/Effects/Combo/APOCALYTIC.mp3")
			PopUpManager.pop_text("APOCALYPTIC!!",baller.global_position)
		5:
			recent_s=Time.get_ticks_msec()
			#if abs(Time.get_ticks_msec()-last_sounded)>5000:
			last_sounded=Time.get_ticks_msec()
			SoundQueue.play("res://Balls/Effects/Combo/SACRILEGIOUS.mp3")
			PopUpManager.pop_text("SACRILEGIOUS!!!",baller.global_position)
		6:
			recent_s=Time.get_ticks_msec()
			#if abs(Time.get_ticks_msec()-last_sounded)>5000:
			last_sounded=Time.get_ticks_msec()
			SoundQueue.play("res://Balls/Fighters/Hong/Super/Combo/SINFULLY STYLISH.mp3")
			PopUpManager.pop_text("!!!SINFULLY STYLISH!!!",baller.global_position)
		7:
			recent_s=Time.get_ticks_msec()
			#if abs(Time.get_ticks_msec()-last_sounded)>5000:
			last_sounded=Time.get_ticks_msec()
			SoundQueue.play("res://Balls/Fighters/Hong/Super/Combo/SUPER SPIRALING STAR.mp3")
			PopUpManager.pop_text("!!!!!SUPER SPIRALING STAR!!!!!",baller.global_position)
var recent_s:=0
var last_sounded:float=0.0


func lose_progress(value):
	
	if abs(Time.get_ticks_msec()-recent_s)<550:
		return
	progress-=value
	
	var prev_rank=current_rank
	if progress<=0.0:
		if current_rank > 1:
			current_rank-=1
			
			combo_extend=combo_length
			progress=resetter
			update_rank_symbol()
		else:
			delete()
			return
	update_ranks_visuals()
	
	if current_rank!=prev_rank:
		baller.data_transfer.emit({"ID":"UPDATE_COMBO","RANK":current_rank})


func update_rank_symbol():
	rank_sss.visible=current_rank==7
	rank_ss.visible=current_rank==6
	rank_s.visible=current_rank==5
	rank_a.visible=current_rank==4
	rank_b.visible=current_rank==3
	rank_c.visible=current_rank==2
	rank_d.visible=current_rank==1

func update_ranks_visuals():
	if rank_s:
		rank_s.value=progress
		rank_a.value=progress
		rank_b.value=progress
		rank_c.value=progress
		rank_d.value=progress
