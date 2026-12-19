/*
	flut — flute, synthesized, ariel basis

	built the way Elhardt built his synthesized orchestra: a careful synthetic
	tone, where the realism comes from the breath, the playing and the space

	the tone		a nearly pure fundamental and a few soft harmonics (the 2nd
					is there: a flute is not a clarinet), richer when louder
	the breath	air in the tone around the pitch, and a little hiss
	tonguing		single notes and phrase starts are tongued: a short "chiff"
					of air, a breath that rises with a small overshoot, a pitch
					that settles; tied notes are slurred
	dynamics		soft = almost a sine, airy; loud = fuller, brighter
	vibrato		in the breath (level) and a little in the pitch, delayed,
					irregular, about 4.8-5.6 Hz
	room			a hall (gkflut_room, 0 = dry)
	ties			slurred, the finger glides; nothing restarts, so no click

	gkflut_vib		vibrato amount, 0 = none .. 1 = normal .. 2 = wide
	gkflut_air		breath in the tone, 0 = clean .. 1 = normal .. 2 = airy
*/

gkflut_vib	init 1
gkflut_air	init 1

; --- flut's room: one per channel, started by the first note -------------
gkflut_room		init .3	; room amount: 0 = dry (e.g. if Cordelia adds its own reverb) .. 1
gSflut_out[]	init 64	; Sinstr_out per channel (kept out of the scheduled event, see below)
gaflut_bus[]		init 64
gkflut_alive[]	init 64	; last time each channel's room ran (s, +1)
giflut_claim[]	init 64	; last time a note started a room for this channel (s, +1)
gkflut_touch[]	init 64
gkflut_timeout	init 10	; a room switches off after this long without notes (s)

; p5 idyn, p6 ich (as loki_release); Sinstr_out comes from gSflut_out
	instr flut_room
idyn		init p5
ich			init p6
Sinstr_out	= gSflut_out[p6 % 64]
idur		init p3
ibus		= ich % 64

ain			= gaflut_bus[ibus]
gaflut_bus[ibus] = 0

; a hall: a short pre-delay, a dense tail, the highs absorbed by the air;
; even and odd channels take the two sides of the reverb (width)
apre		delay ain, .02
awl, awr	reverbsc apre, apre, .8, 6500
awet		= (ich % 2) == 0 ? awl : awr
awet		buthp awet, 150
kroom		= limit(gkflut_room, 0, 1)
aout		= ain * (1 - .25 * kroom) + awet * kroom * .9

ksilent		init 0
if gkflut_touch[ibus] == 1 then
	ksilent	= 0
else
	ksilent	+= 1 / kr
endif
gkflut_touch[ibus] = 0
gkflut_alive[ibus] = times:k() + 1
if ksilent > gkflut_timeout && rms(aout) < ampdbfs(-100) then
	gkflut_alive[ibus] = 0
	turnoff
endif

aenv		init 1
	$CORDELIA_OUT
	endin


	instr flut
	$CORDELIA_QUALITIEs

	itie, itiestatus	tie_status

	; start this channel's room if it isn't running (the claim stops the notes
	; of a chord, all starting in the same cycle, from starting one each)
	ibus		= ich % 64
	inow		= times:i() + 1
	if i(gkflut_alive, ibus) < inow - .5 && giflut_claim[ibus] < inow - .5 then
		giflut_claim[ibus] = inow
		; held (-1) with its own fractional number per channel: two held notes
		; with the same number would be tied into one, and a long positive
		; duration would keep a rendered score running long after its end
		; (no string in this event: Csound drops the fraction of a named
		; instrument number when the event carries a string)
		gSflut_out[ibus] = Sinstr_out
		schedule nstrnum("flut_room") + (ibus + 1) / 1000, 0, -1, 0, 1, ich
	endif

; once per phrase (skipped when tied)
tigoto SKIP_I
	ktime		init 0
	; every variation comes from the note itself, so every channel hears
	; the same player
	iseed		= frac(abs(sin((times:i() * 7.31 + icps * .0173) * 12.9898) * 43758.5453))
	ih1			= frac(abs(sin((iseed + 1) * 12.9898) * 43758.5453))
	ih2			= frac(abs(sin((iseed + 2) * 12.9898) * 43758.5453))
	ih3			= frac(abs(sin((iseed + 3) * 12.9898) * 43758.5453))
	ih4			= frac(abs(sin((iseed + 4) * 12.9898) * 43758.5453))
	ih5			= frac(abs(sin((iseed + 5) * 12.9898) * 43758.5453))
	ih6			= frac(abs(sin((iseed + 6) * 12.9898) * 43758.5453))
	iph			= ih5 * 2 * $M_PI

	iatk		= (.035 + .06 * (1 - idyn)) * (.85 + .3 * ih1)		; breath onset
	irel		= .07 + .06 * idyn
	aenv		cossegr 0, iatk, 1, irel, 0
	ivibrate	= 4.8 + .8 * ih2
	ivibdel		= iatk + .2 + .25 * ih3
	kvibr		= ivibrate * (1 + .04 * sin(2 * $M_PI * .41 * ktime + iph) + .03 * sin(2 * $M_PI * 1.07 * ktime + iph * 2))
	kvib		= lfo(1, kvibr)
	kvibd		= 1 + .2 * sin(2 * $M_PI * .63 * ktime + iph * 3)
	; the breath never quite steady
	kbrj		= .025 * sin(2 * $M_PI * .9 * ktime + iph * 3) + .015 * sin(2 * $M_PI * 2.3 * ktime + iph)
	; tongued only at the start of a phrase
	itongue		= itiestatus <= 0 ? 1 : 0
	idyn_last	init idyn
	icps_last	init icps
SKIP_I:
	xtratim irel

	ktime		+= 1 / kr

	igl		= min(.09, idur/3) ; slide time on ties, set to idur for full-length glissandi

	if itiestatus == -1 || itiestatus == 0 then
		adyn_line	init idyn
		kcps_line	init icps
	else
		adyn_line	cosseg idyn_last, igl, idyn
		kcps_line	cosseg icps_last, igl, icps
	endif

	idyn_last	= idyn
	icps_last	= icps

	kdyn		= k(adyn_line)
	kvd			= limit((ktime - ivibdel) / .6, 0, 1) * kvibd * gkflut_vib
	; pitch: settles from a little below after the tongue, a few cents of vibrato
	kc			= kcps_line * cent(-8 * exp(-ktime / .03) * itongue + 4 * kvib * kvd)
	; breath level: a small overshoot after the tongue, vibrato in the breath
	kbreath		= (1 + .15 * exp(-ktime / .04) * itongue) * (1 + kbrj + .12 * kvib * kvd)
	; harmonics: soft = almost a sine, loud = fuller
	kg2			= ampdb(-22 + 10 * kdyn)
	kg3			= ampdb(-27 + 12 * kdyn)
	kg4			= ampdb(-36 + 14 * kdyn)
	kg5			= ampdb(-44 + 16 * kdyn)
	kair		= (.05 + .07 * (1 - kdyn)) * gkflut_air

; everything that keeps a state is skipped on ties: a filter or oscillator
; restarting there is the click
tigoto SKIP_S
	a1			oscili 1, kc, gisine
	a2			oscili kg2, kc * 2, gisine
	a3			oscili kg3, kc * 3, gisine
	a4			oscili kg4, kc * 4, gisine
	a5			oscili kg5, kc * 5, gisine
	aharm		= a1 + a2 + a3 + a4 + a5
	anz			rand 1, iseed
	anz2		rand 1, ih1
	; air in the tone: noise around the pitch, breathing with the tone
	aairt		butbp anz, kc, kc / 6
	; hiss at the embouchure
	ahiss		butbp anz2, 4500, 5000
	; the chiff of the tongue: a short burst of air above the pitch
	achiff		butbp anz2, min(kc * 2.5, 9000), kc
	asrc		= aharm + aairt * kair * 3 + ahiss * kair * .15 + achiff * .5 * exp(-ktime / .018) * itongue
	; brightness follows the dynamic and the pitch
	aout		butlp asrc, limit(kc * (4 + 6 * kdyn) + 1500, 500, 16000)
	aout		*= aenv * kbreath
	aout		*= .2 * ampdb(-16 + 16 * kdyn ^ .8)
SKIP_S:

	gaflut_bus[ibus] = gaflut_bus[ibus] + aout
	gkflut_touch[ibus] = 1
	endin
