	object_const_def
	const OAKSLAB_OAK
	const OAKSLAB_SCIENTIST1
	const OAKSLAB_SCIENTIST2
	const OAKSLAB_SCIENTIST3
	const OAKSLAB_UNOWNKING

OaksLab_MapScripts:
	def_scene_scripts

	def_callbacks
	callback MAPCALLBACK_NEWMAP, OaksLabPlayMusicCallback

OaksLabNoopScene: ; unreferenced
	end

OaksLabPlayMusicCallback:
    special FadeOutMusic
    endcallback

Oak:
	faceplayer
	opentext
	checkevent EVENT_OPENED_MT_SILVER
	iftrue .CheckBadges
	checkevent EVENT_TALKED_TO_OAK_IN_KANTO
	iftrue .CheckBadges
	writetext OakWelcomeKantoText
	promptbutton
	setevent EVENT_TALKED_TO_OAK_IN_KANTO
.CheckBadges:
	readvar VAR_BADGES
	ifequal NUM_BADGES, .OpenMtSilver
	ifequal NUM_JOHTO_BADGES, .Complain
	sjump .AhGood

.CheckPokedex:
	writetext OakLabDexCheckText
	waitbutton
	special ProfOaksPCBoot
	writetext OakLabGoodbyeText
	waitbutton
	closetext
	end

.OpenMtSilver:
	checkevent EVENT_OPENED_MT_SILVER
	iftrue .UnlockLegendaryBirds
	writetext OakOpenMtSilverText
	promptbutton
	setevent EVENT_OPENED_MT_SILVER

.UnlockLegendaryBirds:
	checkevent EVENT_OAK_TOLD_ABOUT_LEGENDARY_BIRDS
	iftrue .CheckPokedex
	setevent EVENT_OAK_TOLD_ABOUT_LEGENDARY_BIRDS
	clearevent EVENT_ARTICUNO_HIDDEN
	clearevent EVENT_ZAPDOS_HIDDEN
	clearevent EVENT_MOLTRES_HIDDEN
	sjump .CheckPokedex

.Complain:
	writetext OakNoKantoBadgesText
	promptbutton
	sjump .CheckPokedex

.AhGood:
	writetext OakYesKantoBadgesText
	promptbutton
	sjump .CheckPokedex

OaksAssistant1Script:
	jumptextfaceplayer OaksAssistant1Text

OaksAssistant2Script:
	jumptextfaceplayer OaksAssistant2Text

OaksAssistant3Script:
	jumptextfaceplayer OaksAssistant3Text

OaksLabBookshelf:
	jumpstd DifficultBookshelfScript

OaksLabPoster1:
	jumptext OaksLabPoster1Text

OaksLabPoster2:
	jumptext OaksLabPoster2Text

OaksLabTrashcan:
	jumptext OaksLabTrashcanText

OaksLabPC:
	jumptext OaksLabPCText

UnownKingEncounterScript:
    special FadeOutMusic
    pause 20
	opentext
	writetext UnkiDialogue
.MustSayYes:
	yesorno
	iftrue .StartBattle
	sjump .MustSayYes

.StartBattle:
    opentext
  	earthquake 20
   	writetext UnkiCry2
	cry UNOWNKING
	pause 15
	closetext
	loadvar VAR_BATTLETYPE, BATTLETYPE_UNOWNKING
	loadwildmon UNOWNKING, 100
	startbattle
	reloadmapafterbattle
	checkevent EVENT_UNOWNKING_SLOWPOKETAIL
	iftrue .SlowpokeTailEnding
	opentext
	cry UNOWNKING
   	writetext UnkiSecretTalk
	waitbutton
	closetext
	special FadeOutToBlack 
	pause 5
	special ReloadSpritesNoPalettes
	disappear OAKSLAB_UNOWNKING
	setevent EVENT_UNOWNKING_ROADBLOCKS
	playsound SFX_RUN
    pause 15
	special FadeInFromBlack
	pause 30
	special HealParty
	reanchormap
	pause 30
	callasm .DeleteSaveSecret
	pause 10
	end

.SlowpokeTailEnding:
	special FadeOutMusic
	opentext
	cry UNOWNKING
	writetext UnkiSecretAltTalk
	waitbutton
	closetext
	pause 15
	clearflag ENGINE_UNOWNKING_TRIGGER
	setevent EVENT_FOUGHT_UNKI
	setevent EVENT_UNKI_RITUAL
	special FadeOutToWhite
	playsound SFX_WARP_FROM
	waitsfx
	warp SANCTUARY, 13, 48
	end

.DeleteSaveSecret:
	for x, NUM_SRAM_BANKS
	ld a, x
	call .EmptyBankSecret
endr
	ret

.EmptyBankSecret:
	call OpenSRAM
	ld hl, STARTOF(SRAM)
	ld bc, SIZEOF(SRAM)
	xor a
	call ByteFill
	call CloseSRAM
	ret


OakWelcomeKantoText:
	text "OAK: Ah, <PLAY_G>!"
	line "It's good of you"

	para "to come all this"
	line "way to KANTO."

	para "What do you think"
	line "of the trainers"

	para "out here?"
	line "Pretty tough, huh?"
	done

OakLabDexCheckText:
	text "How is your #-"
	line "DEX coming?"

	para "Let's see…"
	done

OakLabGoodbyeText:
	text "If you're in the"
	line "area, I hope you"
	cont "come visit again."
	done

OakOpenMtSilverText:
	text "OAK: Wow! That's"
	line "excellent!"

	para "You collected the"
	line "BADGES of GYMS in"
	cont "KANTO. Well done!"

	para "I was right in my"
	line "assessment of you."

	para "Tell you what,"
	line "<PLAY_G>. I'll make"

	para "arrangements so"
	line "that you can go to"
	cont "MT.SILVER."

	para "MT.SILVER is a big"
	line "mountain that is"

	para "home to many wild"
	line "#MON."

	para "It's too dangerous"
	line "for your average"

	para "trainer, so it's"
	line "off limits. But"

	para "we can make an"
	line "exception in your"
	cont "case, <PLAY_G>."

	para "Go up to INDIGO"
	line "PLATEAU. You can"

	para "reach MT.SILVER"
	line "from there."

	para "And if you can,"
	line "could you help"
	cont "me out?"

	para "Recently, there"
	line "have been"
	cont "sightings of"
	cont "legendary #MON!"

	para "One was headed to"
	line "the Power Plant"
	cont "on ROUTE 10;"

	para "Another resides"
	line "inside Blaine's"
	cont "gym;"

    para "And the third one"
	line "was flying"
	cont "towards"
	cont "MT.SILVER."

	para "Such sightings"
	line "are very rare."

	para "<PLAYER>, I will"
	line "leave it for you"
	cont "to investigate."

	para "This could be"
	line "great for your"
	cont "POKEDEX."

	para "...Speaking of"
	line "which..."
	done

OakNoKantoBadgesText:
	text "OAK: Hmm? You're"
	line "not collecting"
	cont "KANTO GYM BADGES?"

	para "The GYM LEADERS in"
	line "KANTO are as tough"

	para "as any you battled"
	line "in JOHTO."

	para "I recommend that"
	line "you challenge"
	cont "them."
	done

OakYesKantoBadgesText:
	text "OAK: Ah, you're"
	line "collecting KANTO"
	cont "GYM BADGES."

	para "I imagine that"
	line "it's hard, but the"

	para "experience is sure"
	line "to help you."

	para "Come see me when"
	line "you get them all."

	para "I'll have a gift"
	line "for you."

	para "Keep trying hard,"
	line "<PLAY_G>!"
	done

OaksAssistant1Text:
	text "The PROF's #MON"
	line "TALK radio program"

	para "isn't aired here"
	line "in KANTO."

	para "It's a shame--I'd"
	line "like to hear it."
	done

OaksAssistant2Text:
	text "Thanks to your"
	line "work on the #-"
	cont "DEX, the PROF's"

	para "research is coming"
	line "along great."
	done

OaksAssistant3Text:
	text "Don't tell anyone,"
	line "but PROF.OAK'S"

	para "#MON TALK isn't"
	line "a live broadcast."
	done

OaksLabPoster1Text:
	text "Press START to"
	line "open the MENU."
	done

OaksLabPoster2Text:
	text "The SAVE option is"
	line "on the MENU."

	para "Use it in a timely"
	line "manner."
	done

OaksLabTrashcanText:
	text "There's nothing in"
	line "here…"
	done

OaksLabPCText:
	text "There's an e-mail"
	line "message on the PC."

	para "…"

	para "PROF.OAK, how is"
	line "your research"
	cont "coming along?"

	para "I'm still plugging"
	line "away."

	para "I heard rumors"
	line "that <PLAY_G> is"

	para "getting quite a"
	line "reputation."

	para "I'm delighted to"
	line "hear that."

	para "ELM in NEW BARK"
	line "TOWN 8-)"
	done

UnkiCry2:
    text "King! Unkiing!"
	done
	
UnkiDialogue:
	
	text "The Unown King"
	line "stares down at"
	cont "you with his"
	cont "large eye."
	
	para "Battle him?"
    done

UnkiSecretTalk:
    text "Unkiiing..."
	
	para "...O-Oww."
	line "Dude, what the"
	cont "hell??"
	
	para "I was supposed"
	line "to be impossible"
	cont "to beat!"
	
	para "..."
	
	para "Ughhhh..."
	line "You know what?"
	
	para "Screw this, I'm"
	line "going back to"
	cont "my chamber."
	
	para "My work here is"
	line "already done."
	
	para "Plus, I've lost"
	line "motivation to"
	cont "continue killing."
	
	para "Enjoy living in"
	line "an empty region,"
	cont "idiot."
	done

UnkiSecretAltTalk:
    text "..."
	line "SLOWPOKETAIL..."
	
	para "How... How did"
	line "you know?"
	
	para "This was my"
	line "favorite food."

	para "And... You're"
	line "giving it to"
	cont "me?"
	
	para "..."
	
	para "I see..."
	
	para "<PLAYER>."
	line "Through this"
	cont "offering, I can"
	cont "now see that you"
	cont "are worthy."
	
	para "I think you would"
	line "make a good"
	cont "follower."
	
	para "But... For you"
	line "to become a"
	cont "true follower..."
	
	para "Well... Maybe"
	line "it's best that"
	cont "I show you."

	para "Come with me,"
	line "<PLAYER>..."
	done

OaksLab_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  4, 11, PALLET_TOWN, 3
	warp_event  5, 11, PALLET_TOWN, 3

	def_coord_events

	def_bg_events
	bg_event  6,  1, BGEVENT_READ, OaksLabBookshelf
	bg_event  7,  1, BGEVENT_READ, OaksLabBookshelf
	bg_event  8,  1, BGEVENT_READ, OaksLabBookshelf
	bg_event  9,  1, BGEVENT_READ, OaksLabBookshelf
	bg_event  0,  7, BGEVENT_READ, OaksLabBookshelf
	bg_event  1,  7, BGEVENT_READ, OaksLabBookshelf
	bg_event  2,  7, BGEVENT_READ, OaksLabBookshelf
	bg_event  3,  7, BGEVENT_READ, OaksLabBookshelf
	bg_event  6,  7, BGEVENT_READ, OaksLabBookshelf
	bg_event  7,  7, BGEVENT_READ, OaksLabBookshelf
	bg_event  8,  7, BGEVENT_READ, OaksLabBookshelf
	bg_event  9,  7, BGEVENT_READ, OaksLabBookshelf
	bg_event  4,  0, BGEVENT_READ, OaksLabPoster1
	bg_event  5,  0, BGEVENT_READ, OaksLabPoster2
	bg_event  9,  3, BGEVENT_READ, OaksLabTrashcan
	bg_event  0,  1, BGEVENT_READ, OaksLabPC

	def_object_events
	object_event  4,  2, SPRITE_OAK, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, Oak, EVENT_UNOWNKING_AWAKENING
	object_event  1,  8, SPRITE_SCIENTIST, SPRITEMOVEDATA_WALK_LEFT_RIGHT, 1, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, OaksAssistant1Script, EVENT_UNOWNKING_AWAKENING
	object_event  8,  9, SPRITE_SCIENTIST, SPRITEMOVEDATA_WALK_UP_DOWN, 0, 1, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, OaksAssistant2Script, EVENT_UNOWNKING_AWAKENING
	object_event  1,  4, SPRITE_SCIENTIST, SPRITEMOVEDATA_WANDER, 1, 1, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, OaksAssistant3Script, EVENT_UNOWNKING_AWAKENING
	object_event  4,  2, SPRITE_UNKI, SPRITEMOVEDATA_UNKI_BLINK, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, UnownKingEncounterScript, EVENT_UNOWNKING_ROADBLOCKS
