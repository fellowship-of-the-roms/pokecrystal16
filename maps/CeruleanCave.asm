	object_const_def
	const CERULEANCAVE_MEWTWO

CeruleanCave_MapScripts:
	def_scene_scripts

	def_callbacks
	callback MAPCALLBACK_OBJECTS, CeruleanCaveMewtwoCallback

CeruleanCaveMewtwoCallback:
; Keep MEWTWO hidden until RED is beaten.
; This also fixes saves made before the hide flag was set.
	checkevent EVENT_BEAT_RED
	iftrue .MewtwoUnlocked
	setevent EVENT_BEAT_MEWTWO
.MewtwoUnlocked
	endcallback

CeruleanCaveHiddenBerserkGene:
	hiddenitem BERSERK_GENE, EVENT_FOUND_BERSERK_GENE_IN_CERULEAN_CITY

CeruleanCaveMewtwoScript:
	opentext
	writetext CeruleanCaveMewtwoText
	cry MEWTWO
	pause 15
	closetext
	loadwildmon MEWTWO, 85
	loadvar VAR_BATTLETYPE, BATTLETYPE_LEGENDARY
	startbattle
	reloadmapafterbattle
	setevent EVENT_BEAT_MEWTWO
	disappear CERULEANCAVE_MEWTWO
	setval MEWTWO
	special MonCheck
	iffalse .DidntCatchMewtwo
	setevent EVENT_MEWTWO_CAUGHT
	end

.DidntCatchMewtwo:
	opentext
	writetext CeruleanCaveMewtwoFledText
	waitbutton
	closetext
	end

CeruleanCaveMewtwoText:
	text "Myuuu!"
	done

CeruleanCaveMewtwoFledText:
	text "Mewtwo fled"
	line "somewhere..."
	done

CeruleanCave_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  7, 11, CERULEAN_CITY, 7

	def_coord_events

	def_bg_events
	bg_event  7,  3, BGEVENT_ITEM, CeruleanCaveHiddenBerserkGene

	def_object_events
	object_event  7,  3, SPRITE_MONSTER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, CeruleanCaveMewtwoScript, EVENT_BEAT_MEWTWO