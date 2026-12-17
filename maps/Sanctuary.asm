object_const_def
	const SANCTUARY_UNOWN_1
	const SANCTUARY_UNOWN_2
	const SANCTUARY_UNOWN_3
	const SANCTUARY_UNOWN_4
	const SANCTUARY_UNOWN_5
	const SANCTUARY_UNOWN_6
	const SANCTUARY_UNOWNKING
	const SANCTUARY_UNOWN_7
	const SANCTUARY_UNOWN_8
	const SANCTUARY_UNOWN_9
	const SANCTUARY_UNOWN_10
	const SANCTUARY_UNOWN_11

Sanctuary_MapScripts:
	def_scene_scripts

	def_callbacks

SanctuaryUnownScript:
	cry UNOWN
	end

SanctuaryUnownKingScript:
	checkevent EVENT_FOUGHT_UNKI
	iftrue .UnkiRitual
	checkevent EVENT_VANILLA_MODE
	iftrue .VanillaMode
	opentext
	cry UNOWNKING
   	writetext UnkiSanctuaryTalk
	waitbutton
	pause 15
	writetext UnkiSanctuaryTalk2
	waitbutton
	playsound SFX_WARP_FROM
	special FadeOutToBlack
	closetext
	special FadeOutMusic
    pause 60
    playmusic MUSIC_HEAL
    pause 150
    playsound SFX_CALL
    waitsfx
    pause 10
    playsound SFX_CALL
    waitsfx
    pause 10
    playsound SFX_CALL
    waitsfx
    pause 10
    playsound SFX_CALL
    waitsfx
    pause 10
    playsound SFX_CALL
    waitsfx
    pause 10
    playsound SFX_CALL
    pause 10
    playsound SFX_ENTER_DOOR
    pause 60
	setevent EVENT_TALKEDTOUNKI
	setflag ENGINE_UNOWNKING_TRIGGER
	warp PLAYERS_HOUSE_2F, 1, 4
	end
.VanillaMode
	end

.UnkiRitual
	opentext
	cry UNOWNKING
	writetext UnkiSanctuaryRitualBeginning
	waitbutton
	closetext
	applymovement SANCTUARY_UNOWNKING, UnkiMoveBack
	applymovement PLAYER, PlayerMoveForward
	special FadeOutMusic
	pause 10
	opentext
	writetext UnkiSanctuaryRitualSummoningUnowns
	waitbutton
	closetext
	pause 5
	special FadeOutToWhite
	pause 5
	appear SANCTUARY_UNOWN_7
	appear SANCTUARY_UNOWN_8
	appear SANCTUARY_UNOWN_9
	appear SANCTUARY_UNOWN_10
	appear SANCTUARY_UNOWN_11
	clearevent EVENT_UNKI_RITUAL
	callasm UpdateSpritesNow
	sjump .RitualStart

.RitualStart
	pause 15
	cry UNOWN
	pause 15
	special FadeInFromWhite
	pause 30
	playmusic MUSIC_RUINS_OF_ALPH_INTERIOR_SLOW
	callasm SlowDarken
	pause 10
	opentext
	writetext UnkiSanctuaryRitualChant
	waitbutton
	playsound SFX_SUPER_EFFECTIVE
	special FlashBloodRedSlow
	waitsfx
	pause 5
	writetext UnkiSanctuaryRitualChantEnd
	waitbutton
	closetext
	playsound SFX_SUPER_EFFECTIVE
	special FlashBloodRedSlow
	waitsfx
	pause 10
	opentext
	writetext UnkiSanctuaryRitualOffering
	waitbutton
	pause 10
	applymovement SANCTUARY_UNOWNKING, UnkiMoveDown
	pause 5
	writetext UnkiSanctuaryRitualTense
	waitbutton
	closetext
	pause 5
	turnobject PLAYER, UP
	callasm SlowDarken
	opentext
	writetext UnkiSanctuaryRitualOffering2
	waitbutton
	writetext UnkiJust
	waitbutton
	special FadeOutMusic
	writetext UnkiHold
	waitbutton
	disappear SANCTUARY_UNOWNKING
	applymovement PLAYER, HideObjectMovementDeath
	writetext UnkiStill
	waitbutton
	closetext
	pause 5
	playsound SFX_SUPER_EFFECTIVE
	special FlashBloodRed
	special FlashBloodRed
	disappear SANCTUARY_UNOWN_7
	disappear SANCTUARY_UNOWN_8
	disappear SANCTUARY_UNOWN_9
	disappear SANCTUARY_UNOWN_10
	disappear SANCTUARY_UNOWN_11
	special FlashBloodRedSlow
	waitsfx
	pause 120
	opentext
	writetext UnkiUnfortunate
	waitbutton
	pause 30
	cry UNOWN
	pause 60
	closetext
	special VanillaModeCredits
	end

UpdateSpritesNow:
; Draw the appeared objects during the script.
	call UpdateSprites
	ret

SlowDarken::
; Halve the brightness of the BG colors in 8 small steps.
	ldh a, [hCGB]
	and a
	ret z

	ldh a, [rWBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rWBK], a

; Save the colors as they are now.
	ld hl, wBGPals1
	ld de, wBGPals2
	ld bc, 64
	call CopyBytes

	ld c, 1 ; step
.Step
	call .MakeStep
	push bc
	ldh a, [rBGP]
	call DmgToCgbBGPals
	ld c, 6
	call DelayFrames
	pop bc
	inc c
	ld a, c
	cp 9
	jr nz, .Step

	pop af
	ldh [rWBK], a
	ret

.MakeStep:
; Read wBGPals2 and write the colors of this step to wBGPals1.
; c = step (1 to 8).
	ld hl, wBGPals2
	ld de, wBGPals1
	ld b, 32 ; one color is 2 bytes
.Color
	push bc

	xor a
	ld [de], a
	inc de
	ld [de], a
	dec de

; red = (lo & %00011111), in the low byte
	ld a, [hl]
	and %00011111
	call .Scale
	ld [de], a

; green = (((hi & %11) << 3) | (lo >> 5))
	ld a, [hl]
	and %11100000
	swap a
	srl a
	ld b, a
	inc hl
	ld a, [hl]
	dec hl
	and %00000011
	add a
	add a
	add a
	or b
	call .Scale
	push af
; low 3 bits go in the top of the low byte
	and %00000111
	add a
	add a
	add a
	add a
	add a
	push af
	ld a, [de]
	ld b, a
	pop af
	or b
	ld [de], a
; top 2 bits go in the bottom of the high byte
	pop af
	srl a
	srl a
	srl a
	ld b, a
	inc de
	ld a, [de]
	or b
	ld [de], a
	dec de

; blue = ((hi & %01111100) >> 2), in the high byte
	inc hl
	ld a, [hl]
	dec hl
	and %01111100
	srl a
	srl a
	call .Scale
	add a
	add a
	ld b, a
	inc de
	ld a, [de]
	or b
	ld [de], a
	dec de

	inc hl
	inc hl
	inc de
	inc de
	pop bc
	dec b
	jr nz, .Color
	ret

.Scale:
; input: a = color value (0 to 31), c = step (1 to 8)
; output: a = value minus half of its distance to half
	push bc
	push af
	inc a
	srl a ; a = distance to half
	ld b, a
	xor a
.mult
	add b
	dec c
	jr nz, .mult
	srl a
	srl a
	srl a ; a = distance * step / 8
	ld b, a
	pop af
	sub b
	pop bc
	ret

UnkiMoveBack:
	slide_step UP
	slide_step UP
	turn_head DOWN
	step_end

PlayerMoveForward:
	slow_step UP
	turn_head DOWN
	step_end

UnkiMoveDown:
	slow_slide_step DOWN
	step_end

HideObjectMovementDeath:
	hide_object
	step_end

UnkiSanctuaryTalk:
    text "Unkiiing..."
	
	para "...Greetings,"
	line "mortal."
	
	para "I'm not sure how"
	line "you arrived here."
	
	para "But either way,"
	line "I welcome you to"
	cont "my sanctuary."
	
	para "I come here to"
	line "unwind and find"
	cont "some peace when"
	cont "I'm dreaming."
	
	para "Being a deity of"
	line "famine and power"
	cont "can be quite"
	cont "stressful."

	para "So I often come"
	line "here to let my"
	cont "worries fade"
	cont "away..."
	
	para "I find this place"
	line "very soothing"
	cont "amidst the death"
	cont "and destruction."
	
	para "...I'm sure you"
	line "feel the same,"
	cont "don't you?"
	done
	
UnkiSanctuaryTalk2:
    text "<PLAYER>..."
	
	para "I am sorry for"
	line "what I will have"
	cont "to do to you."
	
	para "But it must be"
	line "done."
	
	para "I do want you to"
	line "know this:"
	
	para "I am very"
	line "grateful to you"
	cont "for freeing me"
	cont "from my"
	cont "chamber."
	
	para "Your death may"
	line "be inevitable,"
	cont "but your kindness"
	cont "will forever be"
	cont "appreciated."

	para "...You know, I'm"
	line "gonna let you in"
	cont "on a secret."
	
	para "...I really,"
	line "really, really,"
	cont "REALLY love"
	cont "SLOWPOKETAIL!"
	
	para "I was given one"
	line "as an offering,"
	cont "and it was love"
	cont "at first bite."
	
	para "It is why I hunt"
	line "down Slowpokes all"
	cont "the time!"

	para "Mmmmm..."
	line "Oh! Excuse me, I"
	cont "spaced out for a"
	cont "moment."

	para "Anyway, you"
	line "should probably"
	cont "get going."

	para "I am about to"
	line "wake up from my"
	cont "dream."

	para "At least we got"
	line "to talk face-to-"
	cont "face."
	
	para "Thank you,"
	line "<PLAYER>."

	para "I hope to meet"
	line "you in Kanto."

	para "Goodbye..."
	done

UnkiSanctuaryRitualBeginning:
    text "Welcome to my"
	line "sanctuary."
	
	para "This is where I"
	line "try to find"
	cont "peace when I'm"
	cont "dreaming."
	
	para "This place was"
	line "created as a safe"
	cont "zone for myself."
	
	para "But I'm getting"
	line "ahead of myself."
	
	para "I'm sure you are"
	line "ready, correct?"
	
	para "..."

	para "No need to say"
	line "anything. I'm"
	cont "sure you are."
	
	para "Soon, you will"
	line "become one of"
	cont "us."

	para "And as thanks"
	line "for offering me"
	cont "something I love,"
	cont "this world will"
	cont "be reborn."

	para "Now... Come stand"
	line "on my spot."
	done	

UnkiSanctuaryRitualSummoningUnowns:
    text "UNOWNs!"
	line "Come to me!"
	done

UnkiSanctuaryRitualChant:
    text "Good."

	para "And now, we shall"
	line "begin our chant."

	para "Ahem..."

	para "Ut assecla Regis"
	line "Unown,"

	para "Potestate"
	line "donaberis."

	para "Ut assecla Regis"
	line "Unown,"

	para "Hic mundus"
	line "renovabitur."

	para "Ut assecla Regis"
	line "Unown,"
	
	para "Corpus tuum ab"
	line "oculis rubris"
	cont "gubernabitur."

	para "Ut assecla Regis"
	line "Unown,"

	para "Principi tuo in"
	line "perpetuum devotus"
	cont "eris."

	para "Et ut sectator"
	line "Regis Unown fias,"

	para "Sanguinem tuum"
	line "sacrum bestiae"
	cont "offerre debes."
	done

UnkiSanctuaryRitualChantEnd:

	text "Da nobis"
	line "misericordiam"
	cont "tuam!"

	para "Et da nobis"
	line "potestatem."

	para "Ut te alium"
	line "diem colere"
	cont "possimus."

	para "Et omnes illi"
	line "a bestia"
	cont "interfecti."

	para "Iterum vivere"
	line "poterunt."

	para "Ave regi Unown!"
	done

UnkiSanctuaryRitualOffering:

	text "Do you feel that,"
	line "<PLAYER>?"

	para "That is the"
	line "essence of the"
	cont "UNOWN."

	para "You are one step"
	line "closer to"
	cont "becoming one of"
	cont "us."

	para "All we need..."
	done

UnkiSanctuaryRitualTense:

	text "Is a blood"
	line "offering."
	done

UnkiSanctuaryRitualOffering2:

	text "Now, this will"
	line "likely kill you."

	para "But my lesser"
	line "UNOWNs will"
	cont "keep your body"
	cont "from rotting."

	para "This way, your"
	line "body will"
	cont "forever worship"
	cont "me."

	para "Meanwhile, your"
	line "soul will live"
	cont "on in a new"
	cont "vessel."

	para "And this vessel"
	line "will have my"
	cont "blessing of"
	cont "power."
	done

UnkiJust:

	text "Just..."
	done

UnkiHold:

	text "Hold..."
	done

UnkiStill:

	text "Still..."
	done

UnkiUnfortunate:

	text "It's unfortunate"
	line "to see you go,"
	cont "<PLAYER>."

	para "Even if not"
	line "physically."

	para "But... Perhaps,"
	line "in a new life, we"
	cont "will be great"
	cont "partners."

	para "Alas, it had to"
	line "be done."

	para "Thank you..."

	done

Sanctuary_MapEvents:
	db 0, 0 ; filler

	def_warp_events

	def_coord_events

	def_bg_events

	def_object_events
	object_event 10,  5, SPRITE_UNOWN, SPRITEMOVEDATA_POKEMON, 0, 1, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, SanctuaryUnownScript, -1
	object_event 24,  2, SPRITE_UNOWN, SPRITEMOVEDATA_POKEMON, 0, 1, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, SanctuaryUnownScript, -1
	object_event  3, 13, SPRITE_UNOWN, SPRITEMOVEDATA_POKEMON, 0, 1, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, SanctuaryUnownScript, -1
	object_event 21, 18, SPRITE_UNOWN, SPRITEMOVEDATA_POKEMON, 0, 1, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, SanctuaryUnownScript, -1
	object_event  7, 48, SPRITE_UNOWN, SPRITEMOVEDATA_POKEMON, 0, 1, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, SanctuaryUnownScript, -1
	object_event 18, 42, SPRITE_UNOWN, SPRITEMOVEDATA_POKEMON, 0, 1, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, SanctuaryUnownScript, -1
	object_event 14, 11, SPRITE_UNKI, SPRITEMOVEDATA_UNKI_BLINK, 0, 1, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, SanctuaryUnownKingScript, -1
	object_event 14, 13, SPRITE_UNOWN, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_UNKI_RITUAL
	object_event 12, 12, SPRITE_UNOWN, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_UNKI_RITUAL
	object_event 12, 10, SPRITE_UNOWN, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_UNKI_RITUAL
	object_event 16, 12, SPRITE_UNOWN, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_UNKI_RITUAL
	object_event 16, 10, SPRITE_UNOWN, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_UNKI_RITUAL
