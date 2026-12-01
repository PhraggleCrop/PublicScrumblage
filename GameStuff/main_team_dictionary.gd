extends Node

# probably super messy, but hopefully it's less time consuming then before? - luggi
# with how its coded atm team names can be either all lower case or upper case
# this should probably become a global class so people can append to it like a custom status


var ballInfo = {
	"res://Balls/Fighters/Axom/ball_axom.tscn" : "AXOM",
	"res://Balls/Fighters/Hong/ball_hong.tscn" : "HONG",
	"res://Balls/Fighters/Kordell/ball_kordell.tscn" : "KORDELL",
	"res://Balls/Fighters/Okina/ball_okina.tscn" : "OKINA",
	"res://Balls/Fighters/Jane/ball_jane.tscn" : "JANE",
	"res://Balls/Fighters/Somnia/ball_somnia.tscn" : "SOMNIA",
	"res://Balls/Fighters/Thong/ball_thong.tscn" : "THONG",
	"res://Balls/Fighters/Vee/ball_vee.tscn" : "VEE",
	"res://Balls/Fighters/Hiro/ball_hiro.tscn" : "HIRO",
	"res://Balls/Fighters/Beta/ball_beta.tscn" : "BETA",
	"res://Balls/Fighters/T7/ball_t7.tscn" : "T7",
	"res://Balls/Fighters/Phil/ball_phil.tscn" : "PHIL",
	"res://Balls/Fighters/Katie/ball_katie.tscn" : "KATIE",
	"res://Balls/Fighters/Pootis/ball_pootis.tscn" : "POOTIS",
	"res://Balls/Fighters/HC8/ball_hc8.tscn" : "HC8",
	"res://Balls/Fighters/01/ball_01.tscn":"01",
	"res://Balls/Fighters/Hyla/ball_hyla.tscn":"HYLA",
	"res://Balls/Fighters/Paprika/ball_paprika.tscn":"PAPRIKA",
	"res://Balls/Fighters/Mandalyn/ball_mandalyn.tscn":"MANDALYN",
	"res://Balls/Fighters/Hanate/ball_hanate.tscn":"HANATE",
	"res://Balls/Fighters/Hones/ball_hones.tscn":"HONES",
	"res://Balls/Fighters/Howa/ball_howa.tscn":"HOWA",
	"res://Balls/Fighters/Tsumi/ball_tsumi.tscn":"TSUMI",
	"res://Balls/Fighters/MGG/ball_mgg.tscn":"MGG",
	"res://Balls/Fighters/Annie/ball_annie.tscn":"ANNIE",
	"res://Balls/Fighters/Raylah/ball_raylah.tscn":"RAYLAH",
	"res://Balls/Fighters/Orwyn/ball_orwyn.tscn":"ORWYN",
	"res://Balls/Fighters/Dave/ball_dave.tscn":"DAVE",
	"res://Balls/Fighters/MAI/ball_mai.tscn":"MAI",
	"res://Balls/Fighters/Aonani/ball_aonani.tscn":"AONANI",
	"res://Balls/Fighters/Xeb/ball_xeb.tscn":"XEBRAX",
	"res://Balls/Fighters/Dante/ball_dante.tscn":"DANTE",
	
}

var colorInfo = {
	
	"white": Color("e3e3e3ff"),
	"HANATE":Color("3aa8ff"),
	"AXOM":Color("a65253"),
	"HONG":Color("c82633ff"),
	"KORDELL":Color("0261e7"),
	"OKINA":Color("6ed59eff"),
	"JANE":Color("b6725b"),
	"SOMNIA":Color("7aaeff"),
	"THONG":Color("97e3f6"),
	"VEE":Color("ab679b"),
	"HIRO":Color("cc2f49ff"),
	"BETA":Color("619153"),
	"T7":Color("75ff99"),
	"POOTIS":Color("980e1aff"),
	"HC8":Color("878787"),
	"01":Color("6e967d"),
	"HYLA":Color("75ee84ff"),
	"PAPRIKA":Color("9a76bc"),
	"MANDALYN":Color("8f28c7"),
	"HONES":Color("009971"),
	"PHIL":Color("eac0f8"),
	"SHIRT":Color("8339bd"),
	"KATIE":Color("7ce6c1"),
	"HOWA":Color("00ffaf"),
	"TSUMI":Color("ff5248ff"),
	"SKETCH":Color("53bfec"),
	"MGG":Color("2475bd"),
	"ANNIE":Color("7a70dc"),
	"RAYLAH":Color("de9b40"),
	"ORWYN":Color("874d6d"),
	"DAVE":Color("ffe57f"),
	"MAI":Color("e8271c"),
	"AONANI":Color("d7b1eb"),
	"XEBRAX":Color("96664c"),
	"DANTE":Color("744f9c"),
}

func get_team_data(b1_name,b2_name):
	var pair:Array = [b1_name,b2_name]
	pair.sort()
	
	for i in TeamDictionary.teamData.keys():
		var dup_sort=i.duplicate()
		dup_sort.sort()
		if dup_sort[0]==pair[0] and dup_sort[1]==pair[1]:
			return teamData[i]
	return null


var teamData = {
	["TSUMI","KORDELL"]: {
		"team_name" : "SPEEDPAINT",
		"team_audio" : "res://Balls/Teams/speedpaint_teamname.wav",
		"lines": [
			{
				"line": "\"Haha! See wasnt that a blast dude? We were so in there!\"",
				"color": "KORDELL"
			},
			 
			{
				"line": "\"Yeah! Bring on the Speed Pain(T)!\"",
				"color": "SKETCH"
			},
			{
				"line": "\"Alright, I'll give you guys that one\"",
				"color": "TSUMI"
			}
		]
	},
	["AXOM","MANDALYN"]: {
		"team_name" : "FISH STICKS",
		"team_audio" : "res://Balls/Teams/fishstickz_teamname.wav",
		"lines": [
			{
				"line": "\"Let‘s go eat.\"",
				"color": "MANDALYN"
			},
			 
			{
				"line": "\"YES MA‘AM!\"",
				"color": "AXOM"
			}
		]
	},
	["01","RAYLAH"]: {
		"team_name" : "ROYAL ARTILLERY",
		"team_audio" : "res://Balls/Teams/royalartillery_teamname.wav",
		"lines": [
			{
				"line": "\"Looking closer, you're not a human, almost tricked me!\"",
				"color": "RAYLAH"
			},
			 
			{
				"line": "\"I apologize. Never thought about how close I was to one, haha.\"",
				"color": "01"
			}
		]
	},
	["MGG","THONG"]: {
		"team_name" : "MACHINE LOVE",
		"team_audio" : "res://Balls/Teams/machinelove_teamname.wav",
		"lines": [
			{
				"line": "\"I love your drills!\nCan they also kill people? :3c\"",
				"color": "MGG"
			},
			 
			{
				"line": "\"Ah! Ehh...nooo..\"",
				"color": "THONG"
			}
		]
	},
	["HONG","SOMNIA"]: {
		"team_name" : "DONUT DEMONS",
		"team_audio" : "res://Balls/Teams/donutdemons_teamname.wav",
		"lines": [
			{
				"line": "\"mmfmhghhgh fuckk dude these donutsh are fo fhfng good\"",
				"color": "HONG"
			},
			 
			{
				"line": "\"yeah lemme get a bite\"",
				"color": "SOMNIA"
			}
		]
	},
	["ANNIE","SOMNIA"]: {
		"team_name" : "SLEEPING BEAUTY",
		"team_audio" : "res://Balls/Teams/sleepingbeauty_teamname.wav",
		"lines": [
			{
				"line": "\"They’re hardly awake, it wasn’t even a fight!\"",
				"color": "SOMNIA"
			},
			{
				"line": "\"Did we do too much?\"",
				"color": "ANNIE"
			}
		]
	},
	["MGG","KATIE"]: {
		"team_name" : "PRACTICAL PROBLEMS",
		"team_audio" : "res://Balls/Teams/practicalproblems_teamname.wav",
		"lines": [
			{
				"line": "\"OH OH!1 THINK YOU CAN UPGRADE MY GUNS FOR FREE!? >:D\"",
				"color": "MGG"
			},
			{
				"line": "\"I’ll do it for a tangerine!\"",
				"color": "KATIE"
			},
			{
				"line": "\"IS THAT LIKE A GRENADE OR SOM3THING? :v\"",
				"color": "MGG"
			},
		]
	},
	["HONES","TSUMI"]: {
		"team_name" : "CARPAL TUNNEL",
		"team_audio" : "res://Balls/Teams/carpal_tunnel_teamname.wav",
		"lines": [
			{
				"line": "\"So... we're chill right?\"",
				"color": "TSUMI"
			},
			{
				"line": "\"Why wouldn't we be?\"",
				"color": "HONES"
			},
			{
				"line": "\"Aren't you an assassin?\"",
				"color": "TSUMI"
			},
			{
				"line": "\"Not anymore.\nBesides these fights.\"",
				"color": "HONES"
			},
		]
	},
	["HOWA","HIRO"]: {
		"team_name" : "OBSIDIANBLADE",
		"team_audio" : "res://Balls/Teams/obsidianblade_teamname.wav",
		"lines": [
			{
				"line": "\"Can't beat the mage and warrior duo!\"",
				"color": "HIRO"
			},
			{
				"line": "\"It IS tried and true for a reason!\"",
				"color": "HANATE"
			},
		]
	},
	["HANATE","HIRO"]: {
		"team_name" : "STARFURY",
		"team_audio" : "res://Balls/Teams/starfury_teamname.wav",
		"lines": [
			{
				"line": "\"Can't beat the mage and warrior duo!\"",
				"color": "HIRO"
			},
			{
				"line": "\"It IS tried and true for a reason!\"",
				"color": "HANATE"
			},
		]
	},
	["HONES","JANE"]: {
		"team_name" : "CLOAK&DAGGER",
		"team_audio" : "res://Balls/Teams/cloak&dagger_teamname.wav",
		"lines": [
			{
				"line": "\"Mind letting me take a look at that watch?\"",
				"color": "HONES"
			},
			{
				"line": "\"Careful Sweetie!\"",
				"color": "JANE"
			},
			{
				"line": "\"It's a bit more delicate than that tooth of yours.\"",
				"color": "JANE"
			},
			{
				"line": "\"Surely 'modern' technology isn't that fragile...\"",
				"color": "HONES"
			}
		]
	},
	["SOMNIA","JANE"]: {
		"team_name" : "MS.SANDMEN",
		"team_audio" : "res://Balls/Teams/mssandmen_teamname.wav",
		"lines": [
			{
				"line": "\"Ya know, I could always use another merc for hire <3\"",
				"color": "SOMNIA"
			},
			{
				"line": "\"If you keep making my job this easy, I’m all yours.\"",
				"color": "JANE"
			},
		]
	},
	["KORDELL","OKINA"]: {
		"team_name" : "PARTICLEACCELERATOR",
		"team_audio" : "res://Balls/Teams/particleaccelerator_teamname.wav",
		"lines": [
			{
				"line": "\"Surprised you could keep up\"",
				"color": "OKINA"
			},
			{
				"line": "\"Now where's the fun in slowing down?\"",
				"color": "KORDELL"
			},
		]
	},
	["AXOM","HONG"]: {
		"team_name" : "BAYWATCH",
		"team_audio" : "res://Balls/Teams/baywatch_teamname.wav",
		"lines": [
			{
				"line": "\"Nice weapon.. can I use it as a fork for the BBQ?\"",
				"color": "AXOM"
			},
			{
				"line": "\"Watch it! Do NOT interrupt the grill master!\"",
				"color": "HONG"
			},
		]
	},
	["KORDELL","JANE"]: {
		"team_name" : "BIGEARNERS",
		"team_audio" : "res://Balls/Teams/bigearners_teamname.wav",
		"lines": [
			{
				"line": "\"HAHA cant catch watcha can't see! Right Jane?\"",
				"color": "KORDELL"
			},
			{
				"line": "\"There's no changing that, Blue bolt~\"",
				"color": "JANE"
			},
		]
	},
	["PAPRIKA","AXOM"]: {
		"team_name" : "FEEDINGGROUNDS",
		"team_audio" : "res://Balls/Teams/feedinggrounds_teamname.wav",
		"lines": [
			{
				"line": "\"Good work glubby!  Have some fish flakes.\"",
				"color": "PAPRIKA"
			},
			{
				"line": "\"OM NOM NOM-.\"",
				"color": "AXOM"
			},
		]
	},
	["MANDALYN","VEE"]: {
		"team_name" : "FISTERSISTERS",
		"team_audio" : "res://Balls/Teams/fistersisters_teamname.wav",

		"lines": [
			{
				"line": "\"Nice fighting lefty.\"",
				"color": "MANDALYN"
			},
			{
				"line": "\"...I'll pull your hair out.\"",
				"color": "VEE"
			},
		]
	},
	["T7","BETA"]: {
		"team_name" : "FISTSOFSTEEL",
		"team_audio" : "res://Balls/Teams/fistsofsteel_teamname.wav",
		"lines": [
			{
				"line": "\"Dude, how did you get so huge?\"",
				"color": "T7"
			},
			{
				"line": "\"I learned that to beat a bear, is to become bigger than them.\"",
				"color": "BETA"
			},
		]
	},
	["VEE","MR.POOTIS"]: {
		"team_name" : "HEAVENLYBUSTERS",
		"team_audio" : "res://Balls/Teams/heavenlybusters_teamname.wav",
		"lines": [
			{
				"line": "\"VEE!\"",
				"color": "VEE"
			},
			{
				"line": "\"POOTIS!\"",
				"color": "MR.POOTIS"
			},
			{
				"line": "\"BUSTER!!\"",
				"color": "white"
			},
		]
	},
	["HONG","THONG"]: {
		"team_name" : "HONGTHONG",
		"team_audio" : "res://Balls/Teams/hongthong_teamname.wav",
		"lines": [
			{
				"line": "\"Wooow, love how big your sword is!\" ❤️",
				"color": "THONG"
			},
			{
				"line": "\"Dude im so hard rn.\"",
				"color": "HONG"
			},
			{
				"line": "\"What?\"",
				"color": "THONG"
			},
			{
				"line": "\"What?\"",
				"color": "HONG"
			},
		]
	},
	["PAPRIKA","HIRO"]: {
		"team_name" : "PAPIRO",
		"team_audio" : "res://Balls/Teams/papiro_teamname.wav",
		"lines": [
			{
				"line": "\"It's hard not hitting your little... 'yous' with my sword!\"",
				"color": "HIRO"
			},
			{
				"line": "\"It won't get easier anytime soon!\"",
				"color": "PAPRIKA"
			},
		]
	},
	["HYLA","KORDELL"]: {
		"team_name" : "QUICKYBOUNCIES",
		"team_audio" : "res://Balls/Teams/quickbouncies_teamname.wav",
		"lines": [
			{
				"line": "\"Boom chicka boom boom!\"",
				"color": "HYLA"
			},
			{
				"line": "\"What she said!\"",
				"color": "KORDELL"
			},
		]
	},
	["HC8","01"]: {
		"team_name" : "SEVEREDWIRES",
		"team_audio" : "res://Balls/Teams/severedwires_teamname.wav",
		"lines": [
			{
				"line": "\"Your laser's energy output is impressive.\"",
				"color": "HC8"
			},
			{
				"line": "\"Thanks, it hurts to do.\"",
				"color": "01"
			},
			{
				"line": "\"I must surpass it. Shoot me.\"",
				"color": "HC8"
			},
		]
	},
	["SOMNIA","THONG"]: {
		"team_name" : "SOMNOPHILIA",
		"team_audio" : "res://Balls/Teams/somnophilia_teamname.wav",
		"lines": [
			{
				"line": "\"That was exhausting! I sure could use a nap right now~\"",
				"color": "THONG"
			},
			{
				"line": "\"Quit batting your eyes at me!\"",
				"color": "SOMNIA"
			},
		]
	},
	
	
	
	
	["PHIL","KATIE"]: {
		"team_name" : "WASHINGMACHINE",
		"team_audio" : "res://Balls/Teams/washingmachine_teamname.wav",
		"lines": [
			{
				"line": "\"Would you like a tangerine.\"",
				"color": "KATIE"
			},
			{
				"line": "\"I'll take the tangerine, as long as you take my fashion advice once this is all over.\"",
				"color": "PHIL"
			},
			{
				"line": "\"PLEASE don't listen to him...\"",
				"color": "SHIRT"
			},
		]
	},
	["BETA","HIRO"]: {
		"team_name" : "SWORD&STONE",
		"team_audio" : "res://Balls/Teams/swordnstone_teamname.wav",
		"lines": [
			{
				"line": "\"Apologies if I was too harsh with my punching...\"",
				"color": "BETA"
			},
			{
				"line": "\"No, Beta! You're supposed to pose after winning!\"",
				"color": "HIRO"
			},
		]
	},
	["T7","VEE"]: {
		"team_name" : "VEE-7",
		"team_audio" : "res://Balls/Teams/vee7_teamname.wav",
		"lines": [
			{
				"line": "\"I'm surprised you could keep up!\"",
				"color": "T7"
			},
			{
				"line": "\"I'm as surprised as you are.\"",
				"color": "VEE"
			},
		]
	},
	["AXOM","KORDELL"]: {
		"team_name" : "WHY ARE YOU BLUE",
		"team_audio" : "res://Balls/Teams/team_whyareyoublue.wav",
		"lines": [
			{
				"line": "\"AXOM WHY THE FUCK ARE YOU BLUE\"",
				"color": "KORDELL"
			},
			{
				"line": "\"shhhh.... it's okay...\"",
				"color": "AXOM"
			},
			{
				"line": "\"hue shifted\"",
				"color": "AXOM"
			},
		]
	},
	["HOWA","ORWYN"]: {
		"team_name" : "SHADOW GOD GANG",
		"team_audio" : "res://Balls/Teams/shadowgodgang_teamname.wav",
		"lines": [
			{
				"line": "\"Well then. Nice job pal, I'm off now.\"",
				"color": "HOWA"
			},
			{
				"line": "\"ΜΑΓΟΣ\"",
				"color": "ORWYN"
			},
		]
	},
	["DAVE","MAI"]: {
		"team_name" : "BLADE WARNING",
		"team_audio" : "res://Balls/Teams/bladewarning_teamname.wav",
		"lines": [
			{
				"line": "\"Now that's dealt with, want to join me for practice?\"",
				"color": "MAI"
			},
			{
				"line": "\"As a Backup Dancer? Hell yeah!\"",
				"color": "DAVE"
			},
		]
	},
	["HONG","HIRO"]: {
		"team_name" : "DEVIL MAY KNIGHT",
		"team_audio" : "res://Balls/Teams/devilmayknight_teamname.wav",
		"lines": [
			{
				"line": "\"Jackpot!\"",
				"color": "HONG"
			},
		]
	},
	["HONES","RAYLAH"]: {
		"team_name" : "DEATH METAL",
		"team_audio" : "res://Balls/Teams/deathmetal_teamname.wav",
		"lines": [
			{
				"line": "\"Do these friends of yours last forever? That blade I made recently is still mucking about in my forge.\"",
				"color": "HONES"
			},
			{
				"line": "\"Maybe he's bored!! Have you given him anything to do?\"",
				"color": "RAYLAH"
			},
			{
				"line": "\"...you think that's why?\"",
				"color": "HONES"
			},
		]
	},
	["HIRO","T7"]: {
		"team_name" : "BRAVE&BOLD",
		"team_audio" : "res://GameStuff/brave&bold.wav",
		"lines": [
			{
				"line": "\"All heroes have to pack some firepower!\"",
				"color": "T7"
			},
			{
				"line": "\"...And a great pose to end it all!\"",
				"color": "HIRO"
			},
			{
				"line": "\"Yeah! You get it, little guy!\"",
				"color": "T7"
			},
		]
	},
	["PHIL","ORWYN"]: {
		"team_name" : "WARDROBE WIZARDS",
		"team_audio" : "res://Sounds/wardrobe wizards.wav",
		"lines": [
			{
				"line": "\"ᛋᚢᛗ ᛒᚢᛚᛚᛋᚺᛁᛏ ᚹᛟᚹ ᛚᛟᛟᚴ ᚨᛏ ᛗᛖ ᛏᚨᛚᚴᛁᚾᚷ ᚹᛟᛟᚺᛟᛟ\"",
				"color": "ORWYN"
			},
			{
				"line": "\"Yeah, what the old guy said!\"",
				"color": "PHIL"
			},
			{
				"line": "\"I refused to believe you know what he said...\"",
				"color": "SHIRT"
			},
		]
	},
	["AONANI","SOMNIA"]: {
		"team_name" : "DEMON QUEEN",
		"team_audio" : "res://Sounds/demon queen.wav",
		"lines": [
			{
				"line": "\"Pathetic to even THINK you’re at our level!\"",
				"color": "AONANI"
			},
			{
				"line": "\"After all, we have height and looks on our side ~~<3\"",
				"color": "SOMNIA"
			},
		]
	},
	["PAPRIKA","BETA"]: {
		"team_name" : "PEBBLES",
		"team_audio" : "res://Sounds/pebbles.wav",
		"lines": [
			{
				"line": "\"McDonalds! McDonalds! We want McDonalds!\"",
				"color": "PAPRIKA"
			},
			{
				"line": "\"...Oh dear.\"",
				"color": "BETA"
			},
		]
	},
	["HANATE","ANNIE"]: {
		"team_name" : "SPELLSONG",
		"team_audio" : "res://Sounds/spellsong.wav",
		"lines": [
			{
				"line": "\"You think Leviathan would like my cooking?\"",
				"color": "HANATE"
			},
			{
				"line": "\"He likes apples! You could make an apple pie.\"",
				"color": "ANNIE"
			},
						{
				"line": "\"Oh sweet, pies for all then!\"",
				"color": "HANATE"
			},
		]
	},
	["POOTIS","MGG"]: {
		"team_name" : "HEAVY METTLE",
		"team_audio" : "res://Sounds/heavy mettle.wav",
		"lines": [
			{
				"line": "\"Fire me.\"",
				"color": "MGG"
			},
			{
				"line": "\"...Uh\"",
				"color": "POOTIS"
			},
		]
	},
	["HYLA","RAYLAH"]: {
		"team_name" : "PRINCESS FROG",
		"team_audio" : "res://Sounds/princess frog.wav",
		"lines": [
			{
				"line": "\"So uh...you think your frog friends would be fine with me?\"",
				"color": "RAYLAH"
			},
			{
				"line": "\"Yeah! You're chill!\"",
				"color": "HYLA"
			},
			{
				"line": "\"HAhahHA uh you are cold too!\"",
				"color": "RAYLAH"
			},
		]
	},
	["MAI","01"]: {
		"team_name" : "TWO-SHOT",
		"team_audio" : "res://Sounds/two shot.wav",
		"lines": [
			{
				"line": "\"Want to do a laser show at my next concert?\"",
				"color": "MAI"
			},
			{
				"line": "\"Don't think that'd be entirely safe...\"",
				"color": "01"
			},
		]
	},
	["DAVE","JANE"]: {
		"team_name" : "RAZORBACK",
		"team_audio" : "res://Sounds/TeamAudio/razorback.wav",
		"lines": [
			{
				"line": "\"Sick Moves! Let's do it again!\"",
				"color": "DAVE"
			},
			{
				"line": "\"I think that's enough for me...\"",
				"color": "JANE"
			},
		]
	},
	["DANTE","HONES"]: {
		"team_name" : "VOIDWALKERS",
		"team_audio" : "res://Sounds/TeamAudio/voidwalkers.wav",
		"lines": [
			{
				"line": "\"The void... do you ever use it to go from place to place, Dante?\"",
				"color": "HONES"
			},
			{
				"line": "\"Only if I want to get to some places discreetly.\"",
				"color": "DANTE"
			},
			{
				"line": "\"If you wouldn't mind, I'd like to see if my gem would function in there.\"",
				"color": "HONES"
			},
		]
	},
	["HC8","VEE"]: {
		"team_name" : "RETINA BURNERS",
		"team_audio" : "res://Sounds/TeamAudio/retina burners.wav",
		"lines": [
			{
				"line": "\"Burn that into your memories!\"",
				"color": "VEE"
			},
			{
				"line": "\"Committing battle replay to memory...\"",
				"color": "HC8"
			},
			{
				"line": "\"Not you.\"",
				"color": "VEE"
			},
						{
				"line": "\"Too late.\"",
				"color": "HC8"
			},
		]
	},
	["HOWA","OKINA"]: {
		"team_name" : "SOULBOUND BLADE",
		"team_audio" : "res://Sounds/TeamAudio/soulbound blade.wav",
		"lines": [
			{
				"line": "\"Woo! That was a close one.\"",
				"color": "OKINA"
			},
			{
				"line": "\"Good thing you had help from your 'friend' for this\"",
				"color": "HOWA"
			},
			{
				"line": "\"Does it matter how we won?\"",
				"color": "OKINA"
			},
		]
	},
	["XEBRAX","KATIE"]: {
		"team_name" : "REDSTONE",
		"team_audio" : "res://Sounds/TeamAudio/redstone.wav",
		"lines": [
			{
				"line": "\"I mine, you clack!\"",
				"color": "KATIE"
			},
			{
				"line": "\"Let's Mineclack.\"",
				"color": "XEBRAX"
			},
		]
	},
}

## TEMPLATES ##
# for anything more than 3 lines you can just add onto it and change line_amount to the appropiate amount
	#["CHAR1","CHAR2"]: {
		#"team_name" : "TEAM_NAME",
		#"team_audio" : "TEAMAUDIO",
		#"lines": [
			#{
				#"line": "\"LINE_HERE\"",
				#"color": "CHARNAME"
			#},
			#{
				#"line": "\"LINE_2_HERE\"",
				#"color": "CHARNAME"
			#},
		#]
	#},
