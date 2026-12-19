/*
	guitar.orc — acoustic guitar, physical model, ariel basis

	guitar			score instrument: one plucked string per note
						two polarizations, pluck position, finger/pick hardness
	guitar_body		one per channel, started by the first note:
						six open strings in sympathy + wooden body modes

	duration			the finger stays on the string for the written duration,
						then lifts and mutes it (unless gkguit_ring)
	ties				no new pluck: the string slides (or hammers) to the new pitch

	SETTINGS you can change live:
	gkguit_ring		0 = notes are muted at their end, 1 = let ring (laissez vibrer)
	gkguit_sympa	open-string resonance, 0 = open strings muted .. 1 = free
	gkguit_slide	ties: 1 = slide (glissando), 0 = hammer-on / pull-off
	gkguit_body		body resonance, 0 = bare strings .. 1 = full body
*/

gkguit_ring		init 0
gkguit_sympa	init 1
gkguit_slide	init 1
gkguit_body		init 1

; open strings: E2 A2 D3 G3 B3 E4
giguit_open[]	fillarray 82.41, 110, 146.83, 196, 246.94, 329.63

gSguit_out[]	init 64	; Sinstr_out per channel (kept out of the scheduled event, see below)
gaguit_bus[]	init 64	; strings -> bridge, one bus per channel
gkguit_alive[]	init 64	; last time each channel's body ran (s, +1 so that 0 = never)
giguit_claim[]	init 64	; last time a note started a body for this channel (s, +1)
gkguit_touch[]	init 64	; notes sounding on this channel in this cycle
gkguit_timeout	init 10	; a body switches off after this long without notes (s)


; one string polarization: delay loop with loss filter, sample by sample
; kt60: decay time of the fundamental, kb: loss filter (0 bright .. .5 dark)
opcode guit_string, a, akkk
	setksmps 1
	aexc, kcps, kt60, kb xin
	kw		= 2 * $M_PI * kcps / sr
	; phase delay and gain of the one-pole loss filter at the fundamental
	kpd		= taninv2(kb * sin(kw), 1 - kb * cos(kw)) / kw
	kmag	= (1 - kb) / sqrt(1 - 2 * kb * cos(kw) + kb * kb)
	kg		= limit(10 ^ (-3 / (kcps * kt60)) / kmag, 0, .99999)
	kdel	= limit((sr / kcps - kpd) / sr, 4 / sr, 1 / 20)
	alp		init 0
	adump	delayr 1 / 20
	atap	deltap3 kdel
	alp		= (1 - kb) * atap + kb * alp
	delayw aexc + alp * kg
	xout atap
endop


	instr guitar
	$CORDELIA_QUALITIEs

	itie, itiestatus	tie_status

; once per phrase: how and where the string is plucked (skipped when tied)
tigoto SKIP_I
	; the same pluck in every channel: values from the note, not random:i
	iseed		= times:i() * 7.31 + icps * .0173
	ih1			= frac(abs(sin(iseed * 12.9898) * 43758.5453))
	ih2			= frac(abs(sin(iseed * 78.233) * 24634.6345))
	ih3			= frac(abs(sin(iseed * 39.425) * 51337.1371))
	ibeta		= .1 + .1 * ih1			; pluck point, fraction of the string from the bridge
	iangle		= .55 + .3 * ih2		; share of the vertical polarization
	ipolh		= cent(.4 + ih3)		; horizontal polarization slightly sharp
	kprev		init icps

	idyn_last	init idyn
	icps_last	init icps
SKIP_I:

	; the note's life is its own: the finger lifts at idur, the string
	; keeps vibrating (damped or ringing) and turns itself off once silent
	if itiestatus == -1 || itiestatus == 2 then
		p3 init idur + 12
	endif
	knote_t		init 0
	knote_t		+= 1 / kr

	; start this channel's body if it isn't running. The claim stops the
	; notes of a chord, all starting in the same cycle, from starting one each
	ibus		= ich % 64
	inow		= times:i() + 1
	ialive		= i(gkguit_alive, ibus)
	if ialive < inow - .5 && giguit_claim[ibus] < inow - .5 then
		giguit_claim[ibus] = inow
		; held (-1) with its own fractional number per channel: two held notes
		; with the same number would be tied into one, and a long positive
		; duration would keep a rendered score running long after its end
		; (no string in this event: Csound drops the fraction of a named
		; instrument number when the event carries a string)
		gSguit_out[ibus] = Sinstr_out
		schedule nstrnum("guitar_body") + (ibus + 1) / 1000, 0, -1, 0, 1, ich
	endif

	islide		= i(gkguit_slide)
	isemi		= abs(12 * log2(icps / icps_last))
	igl			= min(.03 + .012 * isemi, idur * .5) ; slide time, set to idur for full-length glissandi
	icut		= 700 + 9000 * idyn ^ 1.5			; soft = round finger, loud = bright attack
	iexc		= .4 + .6 * idyn

	if itiestatus == -1 || itiestatus == 0 then
		; PLUCK
		kcps_line	init icps
		ipl			= .002 + .006 * (1 - idyn)
		aexcenv		linseg 1, ipl, 0, 1, 0
	elseif islide == 1 then
		; SLIDE: the same string travels to the new pitch
		kcps_line	cosseg icps_last, igl, icps
		aexcenv		= 0
	else
		; HAMMER-ON / PULL-OFF: instant, with a small tap
		kcps_line	init icps
		aexcenv		linseg .3, .0015, 0, 1, 0
	endif

	idyn_last	= idyn
	icps_last	= icps

	anz			rand 1, ih1			; same noise in every channel
	aexc		= butlp(anz, icut) * aexcenv * iexc
	; pluck position: the harmonics with a node there are missing
	aexc		= aexc - delay(aexc, ibeta / icps)

	; finger on the string for the written duration, then it lifts and mutes
	krel		= ((itiestatus == -1 || itiestatus == 2) && knote_t >= idur) ? 1 : 0
	kt60on		= 1.5 + 8 * (82 / kcps_line) ^ .7
	kt60off		= .1 + .15 * (82 / kcps_line) ^ .5
	kt60		= (krel == 1 && gkguit_ring < .5) ? kt60off : kt60on
tigoto SKIP_P
	; smoothed, and not restarted on ties (from 0 it would kill the string)
	kt60s		portk kt60, .015
SKIP_P:
	kb			= limit(.35 * (82 / kcps_line) ^ .5, .05, .4)

tigoto SKIP_S
	av			guit_string aexc * iangle, kcps_line, kt60s * .75, kb
	ah			guit_string aexc * (1 - iangle), kcps_line * ipolh, kt60s * 1.25, kb * .8
SKIP_S:
	astr		= av + ah * .8

	; finger squeak while sliding
	kspeed		= abs(log2(kcps_line / kprev)) * kr
	kprev		= kcps_line
	asq			= butbp(anz, 2200 + 800 * kspeed, 1200) * limit(kspeed * .02, 0, .02)

	gaguit_bus[ibus] = gaguit_bus[ibus] + astr * .5 + asq
	gkguit_touch[ibus] = 1

	; off once released and silent
	krms		rms astr
	if krel == 1 && krms < ampdbfs(-90) then
		turnoff
	endif
	endin


; p5 idyn, p6 ich (as loki_release); Sinstr_out comes from gSguit_out
	instr guitar_body
idyn		init p5
ich			init p6
Sinstr_out	= gSguit_out[p6 % 64]
idur		init p3
ibus		= ich % 64
imic		= 1 + .002 * ((ich % 2) * 2 - 1)	; each channel hears the body from a slightly different place

abridge		= gaguit_bus[ibus]
gaguit_bus[ibus] = 0

; SYMPATHY: the six open strings, excited by the bridge, ring for ~6 s
ksym		= gkguit_sympa * .0015	; open strings sit ~20 dB under the played notes
as1			streson abridge * ksym, giguit_open[0], 10 ^ (-3 / (giguit_open[0] * 6))
as2			streson abridge * ksym, giguit_open[1], 10 ^ (-3 / (giguit_open[1] * 6))
as3			streson abridge * ksym, giguit_open[2], 10 ^ (-3 / (giguit_open[2] * 6))
as4			streson abridge * ksym, giguit_open[3], 10 ^ (-3 / (giguit_open[3] * 5))
as5			streson abridge * ksym, giguit_open[4], 10 ^ (-3 / (giguit_open[4] * 5))
as6			streson abridge * ksym, giguit_open[5], 10 ^ (-3 / (giguit_open[5] * 4))
asym		= butlp(as1 + as2 + as3 + as4 + as5 + as6, 4000)
abridge		+= asym

; BODY: resonances in series on the string signal (peaks, no phase
; cancellation between them): air (A0), top plate, higher wood modes
; each: frequency, boost in dB, bandwidth in Hz
adirect		buthp abridge, 70
abody		= adirect
abody		eqfil abody, 98 * imic, 25, ampdb(6 * gkguit_body)
abody		eqfil abody, 204 * imic, 14, ampdb(4.5 * gkguit_body)
abody		eqfil abody, 228 * imic, 16, ampdb(3.5 * gkguit_body)
abody		eqfil abody, 390 * imic, 25, ampdb(4 * gkguit_body)
abody		eqfil abody, 460 * imic, 28, ampdb(3 * gkguit_body)
abody		eqfil abody, 552 * imic, 30, ampdb(2.5 * gkguit_body)
abody		eqfil abody, 650 * imic, 35, ampdb(2.5 * gkguit_body)
abody		eqfil abody, 785 * imic, 45, ampdb(2 * gkguit_body)
abody		eqfil abody, 1010 * imic, 60, ampdb(2 * gkguit_body)
abody		eqfil abody, 1240 * imic, 80, ampdb(1.8 * gkguit_body)
abody		eqfil abody, 1600 * imic, 110, ampdb(1.5 * gkguit_body)
abody		eqfil abody, 2050 * imic, 160, ampdb(1.2 * gkguit_body)
aout		= abody * .7
aout		*= 1.5	; level after the softer body
; a touch of top-end air, as a microphone in front of the soundhole
aout		pareq aout, 5000, ampdb(2), .7, 2

; switch off after gkguit_timeout without notes, once the resonance has gone
ksilent		init 0
if gkguit_touch[ibus] == 1 then
	ksilent	= 0
else
	ksilent	+= 1 / kr
endif
gkguit_touch[ibus] = 0
gkguit_alive[ibus] = times:k() + 1
if ksilent > gkguit_timeout && rms(aout) < ampdbfs(-100) then
	gkguit_alive[ibus] = 0
	turnoff
endif

aenv		init 1
	$CORDELIA_OUT
	endin
