	object_const_def
	const PALLETTOWN_TEACHER
	const PALLETTOWN_FISHER
	const PALLETTOWN_UNOWN1
	const PALLETTOWN_UNOWN2
	const PALLETTOWN_UNOWN3
	const PALLETTOWN_UNOWN4
	const PALLETTOWN_ROCKBYWATER

PalletTown_MapScripts:
	def_scene_scripts

	def_callbacks
	callback MAPCALLBACK_NEWMAP, PalletTownFlypointCallback

PalletTownFlypointCallback:
	setflag ENGINE_FLYPOINT_PALLET
	endcallback

PalletTownUnownScript:
	cry UNOWN
	end

PalletTownTeacherScript:
	jumptextfaceplayer PalletTownTeacherText

PalletTownFisherScript:
	jumptextfaceplayer PalletTownFisherText

PalletTownSign:
	jumptext PalletTownSignText

RedsHouseSign:
	jumptext RedsHouseSignText

RockByWater:
	opentext
	writetext RockByWaterText
	waitbutton
	special FadeOutMusic
	writetext RockByWaterTextPanic
	disappear PALLETTOWN_ROCKBYWATER
	special SilentSaveGame
	special Reset

OaksLabSign:
	jumptext OaksLabSignText

BluesHouseSign:
	jumptext BluesHouseSignText

PalletTownTeacherText:
	text "I'm raising #-"
	line "MON too."

	para "They serve as my"
	line "private guards."
	done

PalletTownFisherText:
	text "Technology is"
	line "incredible!"

	para "You can now trade"
	line "#MON across"
	cont "time like e-mail."
	done

PalletTownSignText:
	text "PALLET TOWN"

	para "A Tranquil Setting"
	line "of Peace & Purity"
	done

RedsHouseSignText:
	text "RED'S HOUSE"
	done

RockByWaterText:
	text "There's a new"
	line "rock by the"
	cont "water."
	cont ""
	cont ""
	cont ""
	cont ""
	cont ""
	cont ""
	cont "Wait, when did it"
	cont "get here???"

	para "This is not"
	line "supposed to"
	cont "be here."

	para "Why is it"
	line "here?"
	done

RockByWaterTextPanic:
	text "Why is it"
	line "here why is"
	cont "it here"
	db "@"
	text_asm
	push bc
	push de
	call RockByWaterOverflow
	pop de
	pop bc
	ld hl, RockByWaterTextEnd
	ret

RockByWaterTextEnd:
	text_end

RockByWaterOverflow:
; Spill the repeating line out of the text box, cover the screen,
; then keep scrolling it until 15 seconds have passed.
; Each step is about 8 frames (WaitBGMap2).
DEF ROCKBYWATER_TOTAL_STEPS EQU 113 ; 113 * 8 frames is about 15 seconds.
	ld a, ROCKBYWATER_TOTAL_STEPS
	ld [wScriptVar], a
	xor a
	ld [wUnusedScriptByte], a ; pattern phase

; Fill the screen above the text box, from row 12 up to row 0.
	ld hl, wTilemap + TEXTBOX_Y * SCREEN_WIDTH
	ld b, TEXTBOX_Y + 1
.FillUp
	call RockByWaterDrawRow
	call RockByWaterStep
	ld de, -SCREEN_WIDTH
	add hl, de
	dec b
	jr nz, .FillUp

; Cover the dialogue box too.
	ld hl, wTilemap + (TEXTBOX_Y + 1) * SCREEN_WIDTH
	ld b, SCREEN_HEIGHT - TEXTBOX_Y - 1
.FillBox
	call RockByWaterDrawRow
	call RockByWaterStep
	ld de, SCREEN_WIDTH
	add hl, de
	dec b
	jr nz, .FillBox

; Keep the repeating line scrolling up until the time runs out.
.Scroll
	ld a, [wScriptVar]
	and a
	jr z, .Done
	call RockByWaterScrollUp
	ld hl, wTilemap + (SCREEN_HEIGHT - 1) * SCREEN_WIDTH
	call RockByWaterDrawRow
	call RockByWaterStep
	jr .Scroll
.Done
	ret

RockByWaterStep:
; Wait for the screen update, then move the pattern and count the step.
	call WaitBGMap2
	ld a, [wUnusedScriptByte]
	add 5 ; 20 characters per row, 15 characters per pattern
	cp 15
	jr c, .phase_ok
	sub 15
.phase_ok
	ld [wUnusedScriptByte], a
	ld a, [wScriptVar]
	and a
	ret z
	dec a
	ld [wScriptVar], a
	ret

RockByWaterDrawRow:
; Draw a row of repeating text and set its palette. hl = start of the row.
	push hl
	ld a, [wUnusedScriptByte]
	ld e, a
	ld d, 0
	ld hl, RockByWaterLeakString
	add hl, de
	ld d, h
	ld e, l
	pop hl
	push hl
	ld c, SCREEN_WIDTH
.Char
	ld a, [de]
	ld [hli], a
	inc de
	dec c
	jr nz, .Char
	pop hl
	push hl
	ld de, wAttrmap - wTilemap
	add hl, de
	ld a, PAL_BG_TEXT
	ld c, SCREEN_WIDTH
.Attr
	ld [hli], a
	dec c
	jr nz, .Attr
	pop hl
	ret

RockByWaterScrollUp:
	ld hl, wTilemap + SCREEN_WIDTH
	ld de, wTilemap
	ld bc, SCREEN_AREA - SCREEN_WIDTH
	call CopyBytes
	ret

RockByWaterLeakString:
	db "why is it here why is it here why is it here "

OaksLabSignText:
	text "OAK #MON"
	line "RESEARCH LAB"
	done

BluesHouseSignText:
	text "BLUE'S HOUSE"
	done

PalletTown_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  5,  5, REDS_HOUSE_1F, 1
	warp_event 13,  5, BLUES_HOUSE, 1
	warp_event 12, 11, OAKS_LAB, 1

	def_coord_events

	def_bg_events
	bg_event  7,  9, BGEVENT_READ, PalletTownSign
	bg_event  3,  5, BGEVENT_READ, RedsHouseSign
	bg_event 13, 13, BGEVENT_READ, OaksLabSign
	bg_event 11,  5, BGEVENT_READ, BluesHouseSign

	def_object_events
	object_event  3,  8, SPRITE_TEACHER, SPRITEMOVEDATA_WANDER, 2, 2, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, PalletTownTeacherScript, EVENT_UNOWNKING_AWAKENING
	object_event 12, 14, SPRITE_FISHER, SPRITEMOVEDATA_WALK_LEFT_RIGHT, 2, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, PalletTownFisherScript, EVENT_UNOWNKING_AWAKENING
	object_event  4, 17, SPRITE_UNOWN, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, PalletTownUnownScript, EVENT_UNOWNKING_ROADBLOCKS
	object_event  5, 17, SPRITE_UNOWN, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, PalletTownUnownScript, EVENT_UNOWNKING_ROADBLOCKS
	object_event  6, 17, SPRITE_UNOWN, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, PalletTownUnownScript, EVENT_UNOWNKING_ROADBLOCKS
	object_event  7, 17, SPRITE_UNOWN, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, PalletTownUnownScript, EVENT_UNOWNKING_ROADBLOCKS
	object_event  2, 15, SPRITE_ROCK, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, RockByWater, EVENT_ROCKBYWATER_HIDDEN
