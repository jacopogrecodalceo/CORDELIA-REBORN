/*
	violin — violin, synthesized, ariel basis

	built the way Elhardt built his synthesized orchestra: careful subtractive
	synthesis, where the realism comes from the playing and the space more
	than from the oscillator

	the bow		each note settles into pitch from slightly below, the filter
					opens with the bow attack; soft = slower bow, darker, more
					hair noise; loud = quicker, brighter
	vibrato		delayed, irregular in rate and depth, moving the pitch and,
					a little, the level (5.4-6.3 Hz, 12-20 cents)
	body			the violin's formants: the air and wood resonances, the nasal
					dip, the bridge hill, the weak lowest register
	room			a hall (gkviolin_room, 0 = dry)
	ties			legato, the finger slides; nothing restarts, so no click

	gkviolin_vib	vibrato amount, 0 = none .. 1 = normal .. 2 = wide
*/

gkviolin_vib	init 1

; --- violin's room: one per channel, started by the first note -------------
gkviolin_room		init .3	; room amount: 0 = dry (e.g. if Cordelia adds its own reverb) .. 1
gSviolin_out[]	init 64	; Sinstr_out per channel (kept out of the scheduled event, see below)
gaviolin_bus[]		init 64
gkviolin_alive[]	init 64	; last time each channel's room ran (s, +1)
giviolin_claim[]	init 64	; last time a note started a room for this channel (s, +1)
gkviolin_touch[]	init 64
gkviolin_timeout	init 10	; a room switches off after this long without notes (s)

; p5 idyn, p6 ich (as loki_release); Sinstr_out comes from gSviolin_out
	instr violin_room
idyn		init p5
ich			init p6
Sinstr_out	= gSviolin_out[p6 % 64]
idur		init p3
ibus		= ich % 64

ain			= gaviolin_bus[ibus]
gaviolin_bus[ibus] = 0

; a hall: a short pre-delay, a dense tail, the highs absorbed by the air;
; even and odd channels take the two sides of the reverb (width)
apre		delay ain, .02
awl, awr	reverbsc apre, apre, .8, 6500
awet		= (ich % 2) == 0 ? awl : awr
awet		buthp awet, 150
kroom		= limit(gkviolin_room, 0, 1)
aout		= ain * (1 - .25 * kroom) + awet * kroom * .9

ksilent		init 0
if gkviolin_touch[ibus] == 1 then
	ksilent	= 0
else
	ksilent	+= 1 / kr
endif
gkviolin_touch[ibus] = 0
gkviolin_alive[ibus] = times:k() + 1
if ksilent > gkviolin_timeout && rms(aout) < ampdbfs(-100) then
	gkviolin_alive[ibus] = 0
	turnoff
endif

aenv		init 1
	$CORDELIA_OUT
	endin


	instr violin
	$CORDELIA_QUALITIEs

	itie, itiestatus	tie_status

	; start this channel's room if it isn't running (the claim stops the notes
	; of a chord, all starting in the same cycle, from starting one each)
	ibus		= ich % 64
	inow		= times:i() + 1
	if i(gkviolin_alive, ibus) < inow - .5 && giviolin_claim[ibus] < inow - .5 then
		giviolin_claim[ibus] = inow
		; held (-1) with its own fractional number per channel: two held notes
		; with the same number would be tied into one, and a long positive
		; duration would keep a rendered score running long after its end
		; (no string in this event: Csound drops the fraction of a named
		; instrument number when the event carries a string)
		gSviolin_out[ibus] = Sinstr_out
		schedule nstrnum("violin_room") + (ibus + 1) / 1000, 0, -1, 0, 1, ich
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

	iatk		= (.07 + .2 * (1 - idyn) ^ 1.5) * (.85 + .3 * ih1)		; bow attack
	irel		= .12 + .12 * idyn
	aenv		cossegr 0, iatk, 1, irel, 0
	; vibrato: delayed, rate and depth breathing
	ivibrate	= 5.4 + 0.9 * ih2
	ivibcent	= 12 + 8 * ih3
	ivibdel		= iatk + .1 + .2 * ih4
	kvibr		= ivibrate * (1 + .05 * sin(2 * $M_PI * .53 * ktime + iph) + .03 * sin(2 * $M_PI * 1.31 * ktime + iph * 2))
	kvib		= lfo(1, kvibr)
	kvibd		= 1 + .2 * sin(2 * $M_PI * .71 * ktime + iph * 3) + .1 * sin(2 * $M_PI * 1.17 * ktime + iph)
	; the bow arm: pressure never quite steady
	kbowj		= .03 * sin(2 * $M_PI * 1.9 * ktime + iph) + .02 * sin(2 * $M_PI * 4.3 * ktime + iph * 4)
	; a second voice of the string, a hair apart (the string's own beating)
	idet		= 1 + 1.5 * ih6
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
	; pitch: settles from below at the start, then the vibrato fades in
	kscoop		= -14 * exp(-ktime / .045)
	kvd			= limit((ktime - ivibdel) / .5, 0, 1) * ivibcent * kvibd * gkviolin_vib
	kc			= kcps_line * cent(kvib * kvd + kscoop)
	; filter: opens with the bow attack, brighter when louder, follows the pitch
	kopen		= .45 + .55 * limit(ktime / iatk, 0, 1)
	kcut		= limit((kc * (2.5 + 7 * kdyn) + 2400 * kdyn) * kopen, 150, 16000)
	; bow hair noise: strongest in the attack and in soft playing
	knoise		= .025 * (.4 + .6 * (1 - kdyn) + 2 * exp(-ktime / .07))

; everything that keeps a state is skipped on ties: a filter or oscillator
; restarting there is the click
tigoto SKIP_S
	a1			vco2 1, kc, 0
	a2			vco2 .3, kc * cent(idet), 0
	anz			rand 1, iseed
	abow		= butbp(anz, 3000, 2600) * knoise
	asrc		moogladder2 a1 + a2 + abow, kcut, .12
	; body formants, in series
	aout		buthp asrc, 190
	aout		eqfil aout, 280, 50, ampdb(7)		; A0, the air in the body
	aout		eqfil aout, 460, 60, ampdb(5)		; B1-, the first big wood mode
	aout		eqfil aout, 550, 70, ampdb(6)		; B1+
	aout		eqfil aout, 1100, 380, ampdb(-5)		; the dip before the bridge hill
	aout		eqfil aout, 2700, 1300, ampdb(6)		; bridge hill: the brilliance
	aout		eqfil aout, 4500, 1500, ampdb(-3)
	aout		butlp aout, 9000
	aout		*= aenv * (1 + kbowj + .025 * kvib * limit(kvd, 0, 30) / 15)
	aout		*= .32 * ampdb(-16 + 16 * kdyn ^ .8)
SKIP_S:

	gaviolin_bus[ibus] = gaviolin_bus[ibus] + aout
	gkviolin_touch[ibus] = 1
	endin
