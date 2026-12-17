Special::
; Run script special de.
	ld hl, SpecialsPointers
	add hl, de
	add hl, de
	add hl, de
	ld b, [hl]
	inc hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, b
	rst FarCall
	ret

INCLUDE "data/events/special_pointers.asm"

UnusedDummySpecial:
	ret

SetPlayerPalette:
	ld a, [wScriptVar]
	ld d, a
	farcall _SetPlayerPalette
	ret

GameCornerPrizeMonCheckDex:
	ld a, [wScriptVar]
	dec a
	call CheckCaughtMon
	ret nz
	ld a, [wScriptVar]
	dec a
	call SetSeenAndCaughtMon
	call FadeToMenu
	ld a, [wScriptVar]
	ld [wNamedObjectIndex], a
	farcall NewPokedexEntry
	call ExitAllMenus
	ret

ShowPokedexEntry:
       ld a, [wScriptVar]
       dec a
       call Script_SetSeenMon
       call FadeToMenu
       ld a, [wScriptVar]
       ld [wNamedObjectIndex], a
       farcall NewPokedexEntry
       call ExitAllMenus
       ret

UnusedSetSeenMon:
	ld a, [wScriptVar]
	dec a
	call SetSeenMon
	ret

FindPartyMonAboveLevel:
	ld a, [wScriptVar]
	ld b, a
	farcall _FindPartyMonAboveLevel
	jr z, FoundNone
	jr FoundOne

FindPartyMonAtLeastThatHappy:
	ld a, [wScriptVar]
	ld b, a
	farcall _FindPartyMonAtLeastThatHappy
	jr z, FoundNone
	jr FoundOne

FindPartyMonThatSpecies:
	ld a, [wScriptVar]
	ld b, a
	farcall _FindPartyMonThatSpecies
	jr z, FoundNone
	jr FoundOne

FindPartyMonThatSpeciesYourTrainerID:
	ld a, [wScriptVar]
	ld b, a
	farcall _FindPartyMonThatSpeciesYourTrainerID
	jr z, FoundNone
	jr FoundOne

FoundOne:
	ld a, TRUE
	ld [wScriptVar], a
	ret

FoundNone:
	xor a
	ld [wScriptVar], a
	ret

NameRival:
	ld b, NAME_RIVAL
	ld de, wRivalName
	farcall _NamingScreen
	ld hl, wRivalName
	ld de, .DefaultName
	call InitName
	ret

.DefaultName:
	db "SILVER@"

NameRater:
	farcall _NameRater
	ret

OverworldTownMap:
	call FadeToMenu
	farcall _TownMap
	call ExitAllMenus
	ret

UnownPrinter:
	call FadeToMenu
	farcall _UnownPrinter
	call ExitAllMenus
	ret

DisplayLinkRecord:
	call FadeToMenu
	farcall _DisplayLinkRecord
	call ExitAllMenus
	ret

PlayersHousePC:
	xor a
	ld [wScriptVar], a
	farcall _PlayersHousePC
	ld a, c
	ld [wScriptVar], a
	ret

CheckMysteryGift:
	ld a, BANK(sMysteryGiftItem)
	call OpenSRAM
	ld a, [sMysteryGiftItem]
	and a
	jr z, .no
	inc a

.no
	ld [wScriptVar], a
	call CloseSRAM
	ret

GetMysteryGiftItem:
	ld a, BANK(sMysteryGiftItem)
	call OpenSRAM
	ld a, [sMysteryGiftItem]
	ld [wCurItem], a
	ld a, 1
	ld [wItemQuantityChange], a
	ld hl, wNumItems
	call ReceiveItem
	jr nc, .no_room
	xor a
	ld [sMysteryGiftItem], a
	call CloseSRAM
	ld a, [wCurItem]
	ld [wNamedObjectIndex], a
	call GetItemName
	ld hl, .ReceiveItemText
	call PrintText
	ld a, TRUE
	ld [wScriptVar], a
	ret

.no_room
	call CloseSRAM
	xor a
	ld [wScriptVar], a
	ret

.ReceiveItemText:
	text_far _ReceiveItemText
	text_end

BugContestJudging:
	farcall _BugContestJudging
	ld a, b
	ld [wScriptVar], a
	ret

MapRadio:
	ld a, [wScriptVar]
	ld e, a
	farcall PlayRadio
	ret

UnownPuzzle:
	call FadeToMenu
	farcall _UnownPuzzle
	ld a, [wSolvedUnownPuzzle]
	ld [wScriptVar], a
	call ExitAllMenus
	ret

SlotMachine:
	call CheckCoinsAndCoinCase
	ret c
	ld a, BANK(_SlotMachine)
	ld hl, _SlotMachine
	call StartGameCornerGame
	ret

CardFlip:
	call CheckCoinsAndCoinCase
	ret c
	ld a, BANK(_CardFlip)
	ld hl, _CardFlip
	call StartGameCornerGame
	ret

UnusedMemoryGame:
	call CheckCoinsAndCoinCase
	ret c
	ld a, BANK(_MemoryGame)
	ld hl, _MemoryGame
	call StartGameCornerGame
	ret

StartGameCornerGame:
	call FarQueueScript
	call FadeToMenu
	ld hl, wQueuedScriptBank
	ld a, [hli]
	push af
	ld a, [hli]
	ld h, [hl]
	ld l, a
	pop af
	rst FarCall
	call ExitAllMenus
	ret

CheckCoinsAndCoinCase:
	ld hl, wCoins
	ld a, [hli]
	or [hl]
	jr z, .no_coins
	ld a, COIN_CASE
	ld [wCurItem], a
	ld hl, wNumItems
	call CheckItem
	jr nc, .no_coin_case
	and a
	ret

.no_coins
	ld hl, .NoCoinsText
	jr .print

.no_coin_case
	ld hl, .NoCoinCaseText

.print
	call PrintText
	scf
	ret

.NoCoinsText:
	text_far _NoCoinsText
	text_end

.NoCoinCaseText:
	text_far _NoCoinCaseText
	text_end

ClearBGPalettesBufferScreen:
	call ClearBGPalettes
	call BufferScreen
	ret

ScriptReturnCarry:
	jr c, .carry
	xor a
	ld [wScriptVar], a
	ret
.carry
	ld a, 1
	ld [wScriptVar], a
	ret

UnusedCheckUnusedTwoDayTimer:
	farcall CheckUnusedTwoDayTimer
	ld a, [wUnusedTwoDayTimer]
	ld [wScriptVar], a
	ret

ActivateFishingSwarm:
	ld a, [wScriptVar]
	ld [wFishingSwarmFlag], a
	ret

StoreSwarmMapIndices::
	ld a, c
	and a
	jr nz, .yanma
; swarm dark cave violet entrance
	ld a, d
	ld [wDunsparceMapGroup], a
	ld a, e
	ld [wDunsparceMapNumber], a
	ret

.yanma
	ld a, d
	ld [wYanmaMapGroup], a
	ld a, e
	ld [wYanmaMapNumber], a
	ret

CheckPokerus:
; Check if a monster in your party has Pokerus
	farcall _CheckPokerus
	jp ScriptReturnCarry

ResetLuckyNumberShowFlag:
	farcall RestartLuckyNumberCountdown
	ld hl, wLuckyNumberShowFlag
	res LUCKYNUMBERSHOW_GAME_OVER_F, [hl]
	farcall LoadOrRegenerateLuckyIDNumber
	ret

CheckLuckyNumberShowFlag:
	farcall _CheckLuckyNumberShowFlag
	jp ScriptReturnCarry

SnorlaxAwake:
; Check if the Poké Flute channel is playing, and if the player is standing
; next to Snorlax.

; outputs:
; wScriptVar is 1 if the conditions are met, otherwise 0.

; check background music
	ld a, [wMapMusic]
	cp MUSIC_POKE_FLUTE_CHANNEL
	jr nz, .nope

	ld a, [wXCoord]
	ld b, a
	ld a, [wYCoord]
	ld c, a

	ld hl, .ProximityCoords
.loop
	ld a, [hli]
	cp -1
	jr z, .nope
	cp b
	jr nz, .nextcoord
	ld a, [hli]
	cp c
	jr nz, .loop

	ld a, TRUE
	jr .done

.nextcoord
	inc hl
	jr .loop

.nope
	xor a
.done
	ld [wScriptVar], a
	ret

.ProximityCoords:
	;   x,  y
	db 33,  8 ; left
	db 34, 10 ; below
	db 35, 10 ; below
	db 36,  8 ; right
	db 36,  9 ; right
	db -1

UnownRadioCheck:
; check background music
	ld a, [wMapMusic]
	cp MUSIC_RUINS_OF_ALPH_RADIO
	jr nz, .nope

	ld a, [wXCoord]
	ld b, a
	ld a, [wYCoord]
	ld c, a

	ld hl, .ProximityCoords
.loop
	ld a, [hli]
	cp -1
	jr z, .nope
	cp b
	jr nz, .nextcoord
	ld a, [hli]
	cp c
	jr nz, .loop

	ld a, TRUE
	jr .done

.nextcoord
	inc hl
	jr .loop

.nope
	xor a
.done
	ld [wScriptVar], a
	ret

.ProximityCoords:
	;   x,  y
	db  2, 25 ; below
	db -1

PlayCurMonCry:
	ld a, [wCurPartySpecies]
	jp PlayMonCry

GameboyCheck:
	ldh a, [hCGB]
	and a
	jr nz, .cgb
	ldh a, [hSGB]
	and a
	jr nz, .sgb
; gb
	xor a ; GBCHECK_GB
	jr .done

.sgb
	ld a, GBCHECK_SGB
	jr .done

.cgb
	ld a, GBCHECK_CGB
.done
	ld [wScriptVar], a
	ret

FadeOutMusic:
	ld a, LOW(MUSIC_NONE)
	ld [wMusicFadeID], a
	ld a, HIGH(MUSIC_NONE)
	ld [wMusicFadeID + 1], a
	ld a, $2
	ld [wMusicFade], a
	ret

CheckVanillaMode:
	ld a, BANK(sVanillaModeFlag)
	call OpenSRAM
	ld a, [sVanillaModeFlag]
	cp VANILLA_MODE_MAGIC_1
	jr nz, .disabled
	ld a, [sVanillaModeFlag + 1]
	cp VANILLA_MODE_MAGIC_2
	ld a, FALSE
	jr nz, .done
	ld a, TRUE
	jr .done
.disabled
	ld a, FALSE
.done
	ld [wScriptVar], a
	call CloseSRAM
	ret

Diploma:
	call FadeToMenu
	farcall _Diploma
	call ExitAllMenus
	ret

PrintDiploma:
	call FadeToMenu
	farcall _PrintDiploma
	call ExitAllMenus
	ret

TrainerHouse:
	ld a, BANK(sMysteryGiftTrainerHouseFlag)
	call OpenSRAM
	ld a, [sMysteryGiftTrainerHouseFlag]
	ld [wScriptVar], a
	jp CloseSRAM


SacrificeMewScript:
	ld a, MEW
	jr SacrificeSpecies

SacrificeCelebiScript:
	ld a, CELEBI
	jr SacrificeSpecies

SacrificeHoohScript:
	ld a, HO_OH
	jr SacrificeSpecies

SacrificeLugiaScript:
	ld a, LUGIA
	jr SacrificeSpecies

SacrificeMewtwoScript:
	ld a, MEWTWO
	jr SacrificeSpecies

SacrificeSuicuneScript:
	ld a, SUICUNE
SacrificeSpecies:
	ld b, a
.loop
	push bc
	xor a
	farcall SelectMonFromParty
	pop bc
	jr c, .loop
	ld a, [wCurPartySpecies]
	cp b
	jr nz, .loop
	xor a ; REMOVE_PARTY
	ld [wPokemonWithdrawDepositParameter], a
	farcall RemoveMonFromPartyOrBoxAlt
	ret

ResetClockAtBedtime:
	farcall InitClockAtBedtime
	ret

Script_SetCaughtMon:
    ld a, [wScriptVar]
    dec a
    ld c, a
    ld hl, wPokedexCaught
    ld b, SET_FLAG
    call PokedexFlagAction
    ret

Script_SetSeenMon:
    ld a, [wScriptVar]
    dec a
    ld c, a
    ld hl, wPokedexSeen
    ld b, SET_FLAG
    call PokedexFlagAction
    ret

Script_SetUnseenMon:
    ld a, [wScriptVar]
    dec a
    ld c, a
    ld hl, wPokedexSeen
    ld b, RESET_FLAG
    call PokedexFlagAction
    ret

Script_SetUncaughtMon:
    ld a, [wScriptVar]
    dec a
    ld c, a
    ld hl, wPokedexCaught
    ld b, RESET_FLAG
    call PokedexFlagAction
    ret

CheckDiplomaPokedex:
    ld b, 1 ; species IDs start at 1
.loop
    ld a, b
    cp MEW
    jr z, .next
    cp CELEBI
    jr z, .next
    cp UNOWNKING
    jr z, .next
    cp GOLD
    jr z, .next

    push bc
    ld a, b
    dec a ; CheckCaughtMon uses a zero-based flag index
    call CheckCaughtMon
    pop bc
    jr z, .incomplete

.next
    inc b
    ld a, b
    cp NUM_POKEMON + 1
    jr c, .loop

    ld a, TRUE
    jr .done

.incomplete
    xor a
.done
    ld [wScriptVar], a
    ret

FlashBloodRed:
	ldh a, [hCGB]
	and a
	ret z

	ldh a, [rWBK]
	push af
	ld a, BANK(wBGPals2)
	ldh [rWBK], a

	; Fill active BG and OBJ palettes with blood red
	ld hl, wBGPals2
	ld bc, 8 palettes
	call .FillBloodRed
	ld hl, wOBPals2
	ld bc, 8 palettes
	call .FillBloodRed

	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ld c, 6 ; flash duration in frames (6 = ~0.1s; raise to hold longer)
	call DelayFrames

	; Restore the map and sprite palettes from wBGPals1 / wOBPals1
	ld hl, wBGPals1
	ld de, wBGPals2
	ld bc, 8 palettes
	call CopyBytes
	ld hl, wOBPals1
	ld de, wOBPals2
	ld bc, 8 palettes
	call CopyBytes

	ld a, TRUE
	ldh [hCGBPalUpdate], a
	call DelayFrame

	pop af
	ldh [rWBK], a
	ret

.FillBloodRed:
; GBC 15-bit RGB: low byte = red (0..31), high byte = 0 (green/blue = 0).
; $18 (24) = deep blood red; $1f (31) = brightest pure red; $10 (16) = darker red.
	ld a, $18
	ld [hli], a
	xor a
	ld [hli], a
	dec bc
	dec bc
	ld a, b
	or c
	jr nz, .FillBloodRed
	ret

FlashBloodRedSlow:
	ldh a, [hCGB]
	and a
	ret z

	ldh a, [rWBK]
	push af
	ld a, BANK(wBGPals2)
	ldh [rWBK], a

	; Start with a full blood-red flash
	ld hl, wBGPals2
	ld bc, 8 palettes
	call FlashBloodRed.FillBloodRed
	ld hl, wOBPals2
	ld bc, 8 palettes
	call FlashBloodRed.FillBloodRed

	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ld c, 6 ; how long the solid-red flash holds before fading (in frames)
	call DelayFrames

	; Smoothly fade back from blood red to wBGPals1 / wOBPals1
	ld c, 1
.fade_loop
	push bc
	ld hl, wBGPals1
	ld de, wBGPals2
	call .FadePaletteBlock
	pop bc

	push bc
	ld hl, wOBPals1
	ld de, wOBPals2
	call .FadePaletteBlock
	pop bc

	ld a, TRUE
	ldh [hCGBPalUpdate], a
	push bc
	ld c, 4 ; frames per fade step (raise to 5-6 for a slower fade)
	call DelayFrames
	pop bc

	inc c
	ld a, c
	cp 8
	jr c, .fade_loop

	; Final step: restore the exact normal palettes
	ld hl, wBGPals1
	ld de, wBGPals2
	ld bc, 8 palettes
	call CopyBytes
	ld hl, wOBPals1
	ld de, wOBPals2
	ld bc, 8 palettes
	call CopyBytes

	ld a, TRUE
	ldh [hCGBPalUpdate], a
	call DelayFrame

	pop af
	ldh [rWBK], a
	ret

.FadePaletteBlock:
	ld b, 32
.color_loop
	push bc
	push de
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	push hl

	; Red: blend from $18 (blood red) toward target Red
	ld a, e
	and $1f
	ld l, a
	ld b, c
	xor a
.r_target
	add l
	dec b
	jr nz, .r_target
	ld l, a
	ld a, 8
	sub c
	ld b, a
	ld a, l
.r_start
	add $18 ; keep this matching the red shade in FlashBloodRed.FillBloodRed
	dec b
	jr nz, .r_start
	rrca
	rrca
	rrca
	and $1f
	ld h, a

	; Green: blend from 0 toward target Green
	ld a, e
	rlca
	rlca
	rlca
	and $07
	ld l, a
	ld a, d
	and $03
	rlca
	rlca
	rlca
	or l
	call .ScaleFromZero
	ld l, a

	and $07
	rrca
	rrca
	rrca
	or h
	ld e, a

	ld a, l
	rrca
	rrca
	rrca
	and $03
	ld h, a

	; Blue: blend from 0 toward target Blue
	ld a, d
	rrca
	rrca
	and $1f
	call .ScaleFromZero
	add a
	add a
	or h

	ld b, a
	ld c, e
	pop hl
	pop de
	ld a, c
	ld [de], a
	inc de
	ld a, b
	ld [de], a
	inc de

	pop bc
	dec b
	jp nz, .color_loop
	ret

.ScaleFromZero:
	ld l, a
	ld b, c
	xor a
.scale_loop
	add l
	dec b
	jr nz, .scale_loop
	rrca
	rrca
	rrca
	and $1f
	ret

VanillaModeCredits:
; Show the credits, then wipe the save and reset.
	farcall RedCredits
	for x, NUM_SRAM_BANKS
	ld a, x
	call .ClearBank
endr
	ld a, BANK(sVanillaModeFlag)
	call OpenSRAM
	ld a, VANILLA_MODE_MAGIC_1
	ld [sVanillaModeFlag], a
	ld a, VANILLA_MODE_MAGIC_2
	ld [sVanillaModeFlag + 1], a
	call CloseSRAM
	jp Reset

.ClearBank:
	call OpenSRAM
	ld hl, STARTOF(SRAM)
	ld bc, SIZEOF(SRAM)
	xor a
	call ByteFill
	call CloseSRAM
	ret
