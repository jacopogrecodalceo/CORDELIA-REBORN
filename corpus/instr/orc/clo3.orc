/*
	clo3.orc — acoustic clo3, physical model, ariel basis

	clo3			score instrument: one plucked string per note
						two polarizations, pluck position, finger/pick hardness
	clo3_body		one per channel, started by the first note:
						six open strings in sympathy + wooden body modes

	duration			the finger stays on the string for the written duration,
						then lifts and mutes it (unless gkclo3_ring)
	ties				no new pluck: the string slides (or hammers) to the new pitch

	SETTINGS you can change live:
	gkclo3_ring		0 = notes are muted at their end, 1 = let ring (laissez vibrer)
	gkclo3_sympa	open-string resonance, 0 = open strings muted .. 1 = free
	gkclo3_slide	ties: 1 = slide (glissando), 0 = hammer-on / pull-off
	gkclo3_body		body resonance, 0 = bare strings .. 1 = full body
*/

gkclo3_ring		init 0
gkclo3_sympa	init 1
gkclo3_slide	init 1
gkclo3_body		init 1

; open strings: E2 A2 D3 G3 B3 E4
giclo3_open[]	fillarray 82.41, 110, 146.83, 196, 246.94, 329.63

gaclo3_bus[]	init 64	; strings -> bridge, one bus per channel
gkclo3_alive[]	init 64	; last time each channel's body ran (s, +1 so that 0 = never)
giclo3_claim[]	init 64	; last time a note started a body for this channel (s, +1)
gkclo3_touch[]	init 64	; notes sounding on this channel in this cycle
gkclo3_timeout	init 10	; a body switches off after this long without notes (s)


; one string polarization: delay loop with loss filter, sample by sample
; kt60: decay time of the fundamental, kb: loss filter (0 bright .. .5 dark)
opcode clo3_string, a, akkk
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


	instr clo3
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
	ialive		= i(gkclo3_alive, ibus)
	if ialive < inow - .5 && giclo3_claim[ibus] < inow - .5 then
		giclo3_claim[ibus] = inow
		; long positive duration, not -1: two held (-1) notes of the same
		; instrument are tied together into one instance (one channel only)
		schedule "clo3_body", 0, 1000000, 0, 1, ich, Sinstr_out
	endif

	islide		= i(gkclo3_slide)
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
	kt60		= (krel == 1 && gkclo3_ring < .5) ? kt60off : kt60on
tigoto SKIP_P
	; smoothed, and not restarted on ties (from 0 it would kill the string)
	kt60s		portk kt60, .015
SKIP_P:
	kb			= limit(.35 * (82 / kcps_line) ^ .5, .05, .4)

tigoto SKIP_S
	av			clo3_string aexc * iangle, kcps_line, kt60s * .75, kb
	ah			clo3_string aexc * (1 - iangle), kcps_line * ipolh, kt60s * 1.25, kb * .8
SKIP_S:
	astr		= av + ah * .8

	; finger squeak while sliding
	kspeed		= abs(log2(kcps_line / kprev)) * kr
	kprev		= kcps_line
	asq			= butbp(anz, 2200 + 800 * kspeed, 1200) * limit(kspeed * .02, 0, .02)

	gaclo3_bus[ibus] = gaclo3_bus[ibus] + astr * .5 + asq
	gkclo3_touch[ibus] = 1

	; off once released and silent
	krms		rms astr
	if krel == 1 && krms < ampdbfs(-90) then
		turnoff
	endif
	endin


; same p-field layout as loki_release: p5 idyn, p6 ich, p7 Sinstr_out
	instr clo3_body
idyn		init p5
ich			init p6
Sinstr_out	init p7
idur		init p3
ibus		= ich % 64
imic		= 1 + .002 * ((ich % 2) * 2 - 1)	; each channel hears the body from a slightly different place

abridge		= gaclo3_bus[ibus]
gaclo3_bus[ibus] = 0

; SYMPATHY: the six open strings, excited by the bridge, ring for ~6 s
ksym		= gkclo3_sympa * .0015	; open strings sit ~20 dB under the played notes
as1			streson abridge * ksym, giclo3_open[0], 10 ^ (-3 / (giclo3_open[0] * 6))
as2			streson abridge * ksym, giclo3_open[1], 10 ^ (-3 / (giclo3_open[1] * 6))
as3			streson abridge * ksym, giclo3_open[2], 10 ^ (-3 / (giclo3_open[2] * 6))
as4			streson abridge * ksym, giclo3_open[3], 10 ^ (-3 / (giclo3_open[3] * 5))
as5			streson abridge * ksym, giclo3_open[4], 10 ^ (-3 / (giclo3_open[4] * 5))
as6			streson abridge * ksym, giclo3_open[5], 10 ^ (-3 / (giclo3_open[5] * 4))
asym		= butlp(as1 + as2 + as3 + as4 + as5 + as6, 4000)
abridge		+= asym

; BODY: resonances in series on the string signal (peaks, no phase
; cancellation between them): air (A0), top plate, higher wood modes
; each: frequency, boost in dB, bandwidth in Hz
adirect		buthp abridge, 70
abody		= adirect
abody		eqfil abody, 98 * imic, 25, ampdb(6 * gkclo3_body)
abody		eqfil abody, 204 * imic, 14, ampdb(4.5 * gkclo3_body)
abody		eqfil abody, 228 * imic, 16, ampdb(3.5 * gkclo3_body)
abody		eqfil abody, 390 * imic, 25, ampdb(4 * gkclo3_body)
abody		eqfil abody, 460 * imic, 28, ampdb(3 * gkclo3_body)
abody		eqfil abody, 552 * imic, 30, ampdb(2.5 * gkclo3_body)
abody		eqfil abody, 650 * imic, 35, ampdb(2.5 * gkclo3_body)
abody		eqfil abody, 785 * imic, 45, ampdb(2 * gkclo3_body)
abody		eqfil abody, 1010 * imic, 60, ampdb(2 * gkclo3_body)
abody		eqfil abody, 1240 * imic, 80, ampdb(1.8 * gkclo3_body)
abody		eqfil abody, 1600 * imic, 110, ampdb(1.5 * gkclo3_body)
abody		eqfil abody, 2050 * imic, 160, ampdb(1.2 * gkclo3_body)
aout		= abody * .7
aout		*= 1.5	; level after the softer body
; a touch of top-end air, as a microphone in front of the soundhole
aout		pareq aout, 5000, ampdb(2), .7, 2

; switch off after gkclo3_timeout without notes, once the resonance has gone
ksilent		init 0
if gkclo3_touch[ibus] == 1 then
	ksilent	= 0
else
	ksilent	+= 1 / kr
endif
gkclo3_touch[ibus] = 0
gkclo3_alive[ibus] = times:k() + 1
if ksilent > gkclo3_timeout && rms(aout) < ampdbfs(-100) then
	gkclo3_alive[ibus] = 0
	turnoff
endif

aenv		init 1
	$CORDELIA_OUT
	endin
