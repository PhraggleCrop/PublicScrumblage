extends Label

@export var ball: BallBodyBase

@export_category("Skin-Specific Quotes")
## A Dictionary where the key is the name of the skin, and the value
## is the quote.
@export var dict_skin:Dictionary[String,String]={}

## Use this Dictionary if you want the skin-specific quote to override
## the ball-specific quotes.
@export var skin_override:Dictionary[String,bool]
@export_category("Ball-Specific Quotes")

## A Dictionary where the key is the name of the opposing ball, and the
## value is the text.
@export var dict_against:Dictionary[String,String]={}
@export_category("Ball + Skin-Specific Quotes")

var dict_special:Dictionary[String, Dictionary]={}

func _ready():
	await get_tree().physics_frame
	EventManager.round_set.connect(set_quote)
	set_quote()
	
func set_quote():
	var parent = ball.get_parent()
	var victim
	for child in parent.get_children():
		if child != ball and child.is_in_group("Main"):
			victim = child
			break
	
	# Checks for the skin and skin-specific quote, then assigns ignore according 
	# to the bool in skin override.
	var ignore: bool
	for i in dict_skin.keys():
		if ball.skin == i:
			#print("Found ", i)
			text = dict_skin[i]
			ignore = skin_override[i]
			break
	
	if !ignore:
		for i in dict_against.keys():
			if victim.name == i:
				#print("Found ", i)
				text = dict_against[i]
				break
	
	for i in dict_special.keys():
		if ball.skin == i:
			for j in dict_special[i].keys():
				if victim.name == j:
					#print("Found ", victim, " + ", ball.skin)
					text = dict_special[i][j]
					break

## Overrides the win quote directly.
func override_quote(win_quote: String):
	text = win_quote

## Dynamically adds the quote according to the skin and opposing ball.
## Call this method at _ready().
func add_special_quote(skin: String, victim: String, quote: String):
	#await EventManager.round_set
	var dict_special_inner:Dictionary[String,String] = ({victim: quote})
	var skin_exists:bool = false
	
	for i in dict_special.keys():
		if skin == i:
			dict_special[i].merge(dict_special_inner)
			skin_exists = true
			break
	
	if !skin_exists:
		var duplicate_special:Dictionary[String,Dictionary] = {skin: dict_special_inner}
		dict_special.merge(duplicate_special)
	set_quote()
