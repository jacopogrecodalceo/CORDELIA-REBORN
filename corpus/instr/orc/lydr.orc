/*
	lydr.orc — synthesized drum kit for LilyPond percussion notation

	The incoming pitch chooses the instrument, as LilyPond itself does: in
	\drummode every drum name is a MIDI note (General MIDI), e.g.
	bd = 36 (C2), sn = 38 (D2), hh = 42 (F#2), cymc = 49 (C#3).
	So a note written as bd sends the pitch of MIDI 36 and plays the kick.

	gilydr_map		0 = MIDI drum pitches (LilyPond \drummode, default)
						1 = drum-staff positions: the note as it sits on a
						    5-line drum staff (F4 = bass drum, C5 = snare,
						    G5 = hi-hat, A5 = crash, F5 = ride ...)

	dynamics			louder = more level, a sharper and brighter attack, a
						harder beater (more click on the kick, more crack and
						wires on the snare, more wash on the cymbals)
	every hit		slightly different (pitch, decay, noise), but identical in
						every channel
	stereo			each piece sits where it is in a kit (drummer's view)
						on even/odd channels, gklydr_width 0 (mono) .. 1
	hi-hat			a closed or pedal hit chokes a ringing open hi-hat
	cymbals			gklydr_let 1 = ring naturally, 0 = choked (hand)
						at the end of the written duration

	LilyPond names (long / short) and their MIDI notes:
	35 acousticbassdrum bda		36 bassdrum bd			37 sidestick ss
	38 acousticsnare sna, snare sn	39 handclap hc			40 electricsnare sne
	41 lowfloortom tomfl			42 closedhihat hhc, hihat hh	43 highfloortom tomfh
	44 pedalhihat hhp			45 lowtom toml			46 openhihat hho, halfopenhihat hhho
	47 lowmidtom tomml			48 himidtom tommh		49 crashcymbal cymc, crashcymbala cymca
	50 hightom tomh				51 ridecymbal cymr, ridecymbala cymra
	52 chinesecymbal cymch		53 ridebell rb			54 tambourine tamb
	55 splashcymbal cyms			56 cowbell cb			57 crashcymbalb cymcb
	58 vibraslap vibs			59 ridecymbalb cymrb		60 hibongo boh (openhibongo boho)
	61 lobongo bol (openlobongo bolo)	62 mutehiconga cghm		63 openhiconga cgho
	64 loconga cgl (openloconga cglo)	65 hitimbale timh		66 lotimbale timl
	67 hiagogo agh				68 loagogo agl			69 cabasa cab
	70 maracas mar				71 shortwhistle whs		72 longwhistle whl
	73 shortguiro guis			74 longguiro guil		75 claves cl
	76 hiwoodblock wbh			77 lowoodblock wbl		78 mutecuica cuim
	79 opencuica cuio			80 mutetriangle trim		81 opentriangle trio (triangle tri)
	(mutehibongo / mutelobongo / muteloconga share the nearest note)
*/

gilydr_map		init 1
gklydr_width	init .7
gklydr_let		init 1

; drum-staff position (MIDI pitch of the written note) -> MIDI drum note
; D4 pedal hh, E4 low floor tom, F4 bass drum, G4 high floor tom, A4 low tom,
; B4 low-mid tom, C5 snare, D5 hi-mid tom, E5 high tom, F5 ride, G5 hi-hat,
; A5 crash, B5 china
gilydr_staff[]	init 128
gilydr_staff[62] = 44
gilydr_staff[64] = 41
gilydr_staff[65] = 36
gilydr_staff[67] = 43
gilydr_staff[69] = 45
gilydr_staff[71] = 47
gilydr_staff[72] = 38
gilydr_staff[74] = 48
gilydr_staff[76] = 50
gilydr_staff[77] = 51
gilydr_staff[79] = 42
gilydr_staff[81] = 49
gilydr_staff[83] = 52

gklydr_hhclose[]	init 64	; last closed / pedal hi-hat per channel (s, +1)


; --- voices -----------------------------------------------------------

; kick: a sine whose pitch falls fast onto ifreq, soft drive, beater click
opcode lydr_kick, a, iiii
	ifreq, idec, idyn, iseed xin
	kt		timeinsts
	kf		= ifreq * (1 + (1.6 + 2.4 * idyn) * exp(-kt / .022))
	aenv	expseg 1, idec, .001
	abody	oscili 1, kf
	idrv	= 1 + 2 * idyn
	abody	= tanh(abody * idrv) / tanh(idrv) * aenv
	anz		rand 1, iseed
	aclk	expseg 1, .004 + .004 * (1 - idyn), .001, 1, .001
	aclk	= butbp(anz, 3500, 3000) * aclk * (.1 + .4 * idyn)
	xout abody + aclk
endop

; snare: two shell modes, the stick crack, and the wires
opcode lydr_snare, a, iiiii
	itone, idec, ibright, idyn, iseed xin
	kt		timeinsts
	kdrop	= 1 + .12 * exp(-kt / .012)
	at1		oscili 1, itone * kdrop
	at2		oscili .6, itone * 1.59 * kdrop
	aten	expseg 1, .1 + .06 * idyn, .001
	anz		rand 1, iseed
	awen	expseg 1, idec, .001
	awire	= buthp(butbp(anz, 4500 * ibright, 6000 * ibright), 1500) * awen
	acen	expseg 1, .012, .001, 1, .001
	acrack	= butbp(anz, 2200, 2500) * acen
	xout (at1 + at2) * aten * (.5 - .2 * idyn) + awire * (.35 + .65 * idyn) + acrack * .6 * idyn
endop

; tom (also bongos, congas): membrane with a falling pitch, two higher
; inharmonic modes that die faster, and the stick
opcode lydr_tom, a, iiiii
	ifreq, idec, idyn, iseed, istick xin
	kt		timeinsts
	kf		= ifreq * (1 + (.05 + .1 * idyn) * exp(-kt / .07))
	a1		oscili 1, kf
	a2		oscili .3, kf * 1.59
	a3		oscili .15, kf * 2.14
	ae1		expseg 1, idec, .001
	ae2		expseg 1, idec * .4, .001
	anz		rand 1, iseed
	ase		expseg 1, .006, .001, 1, .001
	astk	= butbp(anz, min(ifreq * 8, 6000), min(ifreq * 8, 6000)) * ase * istick * (.2 + .5 * idyn)
	xout a1 * ae1 + (a2 + a3) * ae2 + astk
endop

; metal (hi-hats, cymbals, tambourine jingles): six square oscillators at
; inharmonic ratios (the 808 recipe), optionally ring-modulated for a denser
; spectrum, plus noise; the brightness falls as it decays; kchoke damps it
opcode lydr_metal, a, iiiiiik
	ifund, ihp, idec, iring, inoise, iseed, kchoke xin
	isc		= ifund / 205.3
	a1		vco2 1, 205.3 * isc, 10
	a2		vco2 1, 304.4 * isc, 10
	a3		vco2 1, 369.6 * isc, 10
	a4		vco2 1, 522.7 * isc, 10
	a5		vco2 1, 540 * isc, 10
	a6		vco2 1, 800 * isc, 10
	asq		= (a1 + a2 + a3 + a4 + a5 + a6) / 6
	aring	= (a1 * a4 + a2 * a5 + a3 * a6) / 3
	anz		rand 1, iseed
	asrc	= asq * (1 - iring) + aring * iring + anz * inoise
	kt		timeinsts
	kbp		= limit(ihp * (1.4 + 1.2 * exp(-kt / (idec * .25))), 20, sr * .45)
	abp		butbp asrc, kbp, kbp
	ahp		buthp abp + asrc * .3, ihp
	ahp		buthp ahp, ihp
	aenv	expseg 1, idec, .001
	kch		init 1
	if kchoke == 1 then
		kch	*= exp(-1 / (kr * .015))
	endif
	xout ahp * aenv * a(kch)
endop

; three resonant modes excited by a short click (wood, bells, shells)
; f: Hz, t: decay (s), g: gain
opcode lydr_modal, a, iiiiiiiiiii
	if1, it1, ig1, if2, it2, ig2, if3, it3, ig3, iexc, iseed xin
	anz		rand 1, iseed
	aex		expseg 1, .0015, .001, 1, .001
	aexc	= butlp(anz, iexc) * aex
	am1		mode aexc, if1, $M_PI * if1 * it1 / 6.91
	am2		mode aexc, if2, $M_PI * if2 * it2 / 6.91
	am3		mode aexc, if3, $M_PI * if3 * it3 / 6.91
	xout am1 * ig1 + am2 * ig2 + am3 * ig3
endop

; shaken / scraped noise (maracas, cabasa, tambourine body)
opcode lydr_shaker, a, iiiii
	icf, ibw, iatk, idec, iseed xin
	anz		rand 1, iseed
	aenv	cosseg 0, iatk, 1, idec, 0
	xout butbp(anz, icf, ibw) * aenv
endop

; hand clap: four quick bursts and a short room tail
opcode lydr_clap, a, ii
	idyn, iseed xin
	anz		rand 1, iseed
	ab		expseg 1, .007, .001, 1, .001
	aenv	= ab + delay(ab, .010) * .8 + delay(ab, .021) * .7 + delay(ab, .033) * .95
	at		expseg 1, .15 + .1 * idyn, .001
	aenv	+= delay(at, .033) * .3
	xout buthp(butbp(anz, 1200, 1400), 400) * aenv
endop

; guiro: a train of scrapes
opcode lydr_guiro, a, iii
	idur, idyn, iseed xin
	krate	linseg 32, idur, 46
	aimp	mpulse 1, 1 / krate
	anz		rand 1, iseed
	asrc	= butbp(anz * .3 + aimp, 3200, 2200)
	ares	mode asrc, 1800, 12
	aenv	cosseg 0, .01, 1, idur - .02, .7, .01, 0
	xout (asrc + ares * .05) * aenv
endop

; cuica: a friction drum, its pitch rising under the hand
opcode lydr_cuica, a, iiii
	if0, if1, idur, iseed xin
	kf		expseg if0, idur * .8, if1, idur * .2, if1 * .95
	asrc	vco2 1, kf, 12
	af		butbp asrc, kf * 2.2, kf
	aenv	cosseg 0, .015, 1, idur - .04, .6, .025, 0
	xout (asrc * .4 + af) * aenv
endop

; vibraslap: a rattle slowing down
opcode lydr_vibraslap, a, ii
	idur, iseed xin
	krate	expseg 30, idur, 18
	aimp	mpulse 1, 1 / krate
	am1		mode aimp, 2850, 60
	am2		mode aimp, 3650, 50
	aenv	expseg 1, idur, .001
	xout (am1 + am2) * aenv * .5
endop


	instr lydr
	$CORDELIA_QUALITIEs

	; which piece: from the incoming pitch
	inote		= round(69 + 12 * log2(icps / A4))
	if gilydr_map == 1 then
		inote	= gilydr_staff[limit(inote, 0, 127)]
	endif

	; the same hit in every channel: variations from the hit, not random:i
	iseed		= frac(abs(sin((times:i() * 7.31 + inote * .173) * 12.9898) * 43758.5453))
	ih2			= frac(abs(sin(iseed * 78.233) * 24634.6345))
	itol		= 1 + (ih2 - .5) * .02		; ±1% pitch
	idtol		= 1 + (iseed - .5) * .16	; ±8% decay
	ibus		= ich % 64

	; defaults
	itype		= 0
	ipan		= .5
	igain		= 1
	ilife		= .5

	; --- what each note is --------------------------------------------
	if inote == 35 then				; acoustic bass drum: lower, longer
		itype = 1
		if1 = 46 * itol
		idec = (.5 + .3 * idyn) * idtol
	elseif inote == 36 then			; bass drum
		itype = 1
		if1 = 55 * itol
		idec = (.35 + .25 * idyn) * idtol
	elseif inote == 37 then			; side stick: rim click, woody
		itype = 5
		if1 = 1750 * itol
		it1 = .04
		ig1 = 1
		if2 = 470 * itol
		it2 = .06
		ig2 = .7
		if3 = 3100 * itol
		it3 = .02
		ig3 = .4
		iexc = 9000
		ipan = .45
		igain = .9
	elseif inote == 38 then			; acoustic snare
		itype = 2
		if1 = 185 * itol
		idec = (.18 + .14 * idyn) * idtol
		ibright = .8 + .4 * idyn
		ipan = .45
	elseif inote == 39 then			; hand clap
		itype = 8
		ipan = .5
	elseif inote == 40 then			; electric snare: higher, tighter, brighter
		itype = 2
		if1 = 230 * itol
		idec = (.12 + .08 * idyn) * idtol
		ibright = 1.2 + .3 * idyn
		ipan = .45
	elseif inote == 41 || inote == 43 || inote == 45 || inote == 47 || inote == 48 || inote == 50 then
		; toms, from the low floor tom to the high tom
		itype = 3
		itom = (inote == 41 ? 0 : (inote == 43 ? 1 : (inote == 45 ? 2 : (inote == 47 ? 3 : (inote == 48 ? 4 : 5)))))
		if1 = 82 * 1.18 ^ itom * itol
		idec = (.9 - .1 * itom) * (.7 + .3 * idyn) * idtol
		ipan = .78 - .08 * itom
		istick = 1
		igain = .8
	elseif inote == 42 then			; closed hi-hat
		itype = 4
		if1 = 410 * itol
		ihp = 7000
		idec = (.05 + .04 * idyn) * idtol
		iring = .3
		inoise = .25
		ipan = .3
		igain = 1.1
		ihhclose = 1
	elseif inote == 44 then			; pedal hi-hat: the chick of the closing cymbals
		itype = 4
		if1 = 380 * itol
		ihp = 5000
		idec = (.07 + .02 * idyn) * idtol
		iring = .3
		inoise = .35
		ipan = .32
		igain = .6
		ihhclose = 1
	elseif inote == 46 then			; open hi-hat (choked by a closed / pedal hit)
		itype = 4
		if1 = 410 * itol
		ihp = 6500
		idec = (.6 + .4 * idyn) * idtol
		iring = .35
		inoise = .3
		ipan = .3
		igain = .8
		ihh = 1
	elseif inote == 49 || inote == 57 then	; crash cymbals a / b
		itype = 4
		if1 = (inote == 49 ? 470 : 520) * itol
		ihp = 3500
		idec = (2.2 + 1.3 * idyn) * idtol
		iring = .7
		inoise = .5
		ipan = inote == 49 ? .25 : .7
		igain = .65
		icym = 1
	elseif inote == 51 || inote == 59 then	; ride cymbals: less wash, a clear ping
		itype = 9
		if1 = (inote == 51 ? 330 : 360) * itol
		ihp = 4500
		idec = (2.5 + 1 * idyn) * idtol
		iring = .5
		inoise = .15
		ipan = inote == 51 ? .78 : .2
		igain = 1.4
		icym = 1
	elseif inote == 52 then			; china: trashy, darker, quick bloom
		itype = 4
		if1 = 300 * itol
		ihp = 2500
		idec = (1.5 + .8 * idyn) * idtol
		iring = 1
		inoise = .7
		ipan = .85
		igain = .9
		icym = 1
		ichina = 1
	elseif inote == 53 then			; ride bell
		itype = 5
		if1 = 1046 * itol
		it1 = 1.6
		ig1 = 1
		if2 = 2510 * itol
		it2 = .9
		ig2 = .6
		if3 = 3790 * itol
		it3 = .5
		ig3 = .35
		iexc = 7000
		ipan = .75
		igain = .08
		icym = 1
	elseif inote == 54 then			; tambourine: jingles and skin
		itype = 10
		ipan = .6
	elseif inote == 55 then			; splash: small, fast, bright
		itype = 4
		if1 = 620 * itol
		ihp = 5000
		idec = (.8 + .5 * idyn) * idtol
		iring = .6
		inoise = .5
		ipan = .35
		igain = .8
		icym = 1
	elseif inote == 56 then			; cowbell
		itype = 5
		if1 = 562 * itol
		it1 = .35
		ig1 = 1
		if2 = 845 * itol
		it2 = .3
		ig2 = .8
		if3 = 1610 * itol
		it3 = .1
		ig3 = .3
		iexc = 6000
		ipan = .6
		igain = .3
	elseif inote == 58 then			; vibraslap
		itype = 11
		ipan = .65
	elseif inote >= 60 && inote <= 64 then	; bongos and congas
		itype = 3
		if1 = (inote == 60 ? 395 : (inote == 61 ? 290 : (inote == 64 ? 196 : 300))) * itol
		; mute hi conga: very short; open: rings
		idec = (inote == 62 ? .08 : (inote <= 61 ? .22 : .45)) * idtol
		ipan = inote <= 61 ? .62 : .38
		istick = .4		; a hand, not a stick
		igain = .8
	elseif inote == 65 || inote == 66 then	; timbales: metal shells ring
		itype = 5
		if1 = (inote == 65 ? 420 : 315) * itol
		it1 = .45
		ig1 = 1
		if2 = if1 * 1.52
		it2 = .3
		ig2 = .55
		if3 = if1 * 6.1
		it3 = .08
		ig3 = .5
		iexc = 8000
		ipan = inote == 65 ? .7 : .78
		igain = inote == 65 ? .32 : .6
	elseif inote == 67 || inote == 68 then	; agogo bells
		itype = 5
		if1 = (inote == 67 ? 920 : 690) * itol
		it1 = .5
		ig1 = 1
		if2 = if1 * 2.35
		it2 = .3
		ig2 = .4
		if3 = if1 * 4.1
		it3 = .15
		ig3 = .2
		iexc = 7000
		ipan = .35
		igain = .5
	elseif inote == 69 then			; cabasa
		itype = 6
		if1 = 7500
		ibw = 5000
		iatk = .006
		idec = .09
		ipan = .4
		igain = .9
	elseif inote == 70 then			; maracas
		itype = 6
		if1 = 9000
		ibw = 6000
		iatk = .004
		idec = .05
		ipan = .6
		igain = 1
	elseif inote == 71 || inote == 72 then	; whistles
		itype = 7
		if1 = (inote == 71 ? 2350 : 2250) * itol
		idec = inote == 71 ? .12 : .55
		ipan = .5
		igain = .5
	elseif inote == 73 || inote == 74 then	; guiro
		itype = 12
		idec = inote == 73 ? .14 : .45
		ipan = .55
		igain = 1.5
	elseif inote == 75 then			; claves
		itype = 5
		if1 = 2500 * itol
		it1 = .18
		ig1 = 1
		if2 = 6750 * itol
		it2 = .05
		ig2 = .25
		if3 = 1200 * itol
		it3 = .03
		ig3 = .1
		iexc = 10000
		ipan = .45
		igain = .5
	elseif inote == 76 || inote == 77 then	; wood blocks
		itype = 5
		if1 = (inote == 76 ? 1250 : 840) * itol
		it1 = .09
		ig1 = 1
		if2 = if1 * 2.7
		it2 = .04
		ig2 = .35
		if3 = if1 * .5
		it3 = .03
		ig3 = .2
		iexc = 9000
		ipan = inote == 76 ? .55 : .62
		igain = inote == 76 ? .7 : .35
	elseif inote == 78 || inote == 79 then	; cuica
		itype = 13
		if1 = (inote == 78 ? 330 : 360) * itol
		if2 = inote == 78 ? if1 * 1.2 : if1 * 2.1
		idec = inote == 78 ? .12 : .32
		ipan = .4
		igain = .9
	elseif inote == 80 || inote == 81 then	; triangle mute / open
		itype = 5
		if1 = 1650 * itol
		it1 = inote == 80 ? .08 : 2.5
		ig1 = 1
		if2 = 4720 * itol
		it2 = inote == 80 ? .06 : 1.8
		ig2 = .6
		if3 = 7930 * itol
		it3 = inote == 80 ? .04 : 1.2
		ig3 = .4
		iexc = 12000
		ipan = .3
		igain = .35
	else
		prints "lydr: no drum on MIDI note %d\n", inote
	endif

	; --- life: as long as the longest decay ----------------------------
	if itype == 1 || itype == 2 || itype == 3 || itype == 4 || itype == 9 then
		ilife = idec + .05
	elseif itype == 5 then
		ilife = max(it1, it2, it3) + .05
	elseif itype == 6 then
		ilife = iatk + idec + .05
	elseif itype == 7 || itype == 12 || itype == 13 then
		ilife = idec + .02
	elseif itype == 8 then
		ilife = .45
	elseif itype == 10 then
		ilife = .45
	elseif itype == 11 then
		ilife = 1.3
	endif
	p3 init ilife
	if itype == 0 then
		turnoff
	endif

	; --- chokes ---------------------------------------------------------
	istart		= times:i() + 1
	kchoke		init 0
	kfirst		init 1
	; a closed or pedal hit marks its time (once) ...
	if ihhclose == 1 && kfirst == 1 then
		gklydr_hhclose[ibus] = times:k() + 1
	endif
	kfirst		= 0
	; ... and an open hi-hat that started before it on this channel closes
	if ihh == 1 && gklydr_hhclose[ibus] > istart + .001 then
		kchoke = 1
	endif
	; cymbals: choked by hand at the end of the written duration
	if icym == 1 && gklydr_let < .5 && timeinsts() >= idur then
		kchoke = 1
	endif

	; --- sound ------------------------------------------------------------
	if itype == 1 then
		aout	lydr_kick if1, idec, idyn, iseed
	elseif itype == 2 then
		aout	lydr_snare if1, idec, ibright, idyn, iseed
	elseif itype == 3 then
		aout	lydr_tom if1, idec, idyn, iseed, istick
	elseif itype == 4 || itype == 9 then
		; harder hits: more wash (noise) and a brighter cymbal
		aout	lydr_metal if1, ihp * (.85 + .3 * idyn), idec, iring, inoise * (.6 + .8 * idyn), iseed, kchoke
		if itype == 9 then
			; ride ping: the stick on the bow
			aping	lydr_modal 5100 * itol, .9, 1, 6900 * itol, .6, .5, 3400 * itol, 1.2, .4, 9000, ih2
			aout	= aout + aping * .004 * (1 - kchoke)
		endif
		if ichina == 1 then
			aout	= tanh(aout * 3) * .5
		endif
	elseif itype == 5 then
		aout	lydr_modal if1, it1, ig1, if2, it2, ig2, if3, it3, ig3, iexc * (.6 + .4 * idyn), iseed
		aout	*= 2
	elseif itype == 6 then
		aout	lydr_shaker if1, ibw, iatk, idec, iseed
	elseif itype == 7 then
		; pea whistle: a fast warble
		kvib	= 1 + .025 * sin(2 * $M_PI * 28 * timeinsts())
		aw		oscili 1, if1 * kvib
		aen		cosseg 0, .01, 1, idec - .03, .8, .02, 0
		aout	= aw * aen
	elseif itype == 8 then
		aout	lydr_clap idyn, iseed
	elseif itype == 10 then
		aj		lydr_metal 900 * itol, 6000, .3 + .1 * idyn, .5, .4, iseed, kchoke
		ask		lydr_shaker 4500, 3000, .002, .08, ih2
		aout	= aj + ask * .4
	elseif itype == 11 then
		aout	lydr_vibraslap 1.2, iseed
	elseif itype == 12 then
		aout	lydr_guiro idec, idyn, iseed
	elseif itype == 13 then
		aout	lydr_cuica if1, if2, idec, iseed
	else
		aout	= 0
	endif

	; level: the dynamic, a softer start for quiet hits
	aout		*= idyn * igain * .5

	; stereo: where the piece sits in the kit, on even / odd channels
	iside		= (ich % 2) == 0 ? 1 - ipan : ipan
	kw			= limit(gklydr_width, 0, 1)
	kpan		= .5 + (iside - .5) * kw
	aout		*= sqrt(kpan * 2) * .85

	aenv		init 1
	$CORDELIA_OUT
	endin
