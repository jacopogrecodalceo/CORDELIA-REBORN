/*
	guitar2.orc — warm guitar: nylon, felt, lo-fi. Physical model, ariel basis
	(same engine as guitar.orc; both can be loaded together)

	guitar2			score instrument: one plucked string per note
	guitar2_body	one per channel, started by the first note:
						open strings in sympathy, body, lo-fi tape

	gkguit2_warm	the character, morphing continuously:
						0   steel string (as guitar)
						.5  nylon: flesh pluck, dark short strings, classical body
						1   felt: padded strike, damped strings, lo-fi tape
						(pluck values are taken when a note starts, string,
						body and tape follow live)

	duration			the finger stays on the string for the written duration,
						then lifts and mutes it (unless gkguit2_ring)
	ties				no new pluck: the string slides (or hammers) to the new pitch

	SETTINGS you can change live:
	gkguit2_warm	0 steel .. .5 nylon .. 1 felt + lo-fi
	gkguit2_ring	0 = notes are muted at their end, 1 = let ring (laissez vibrer)
	gkguit2_sympa	open-string resonance, 0 = open strings muted .. 1 = free
	gkguit2_slide	ties: 1 = slide (glissando), 0 = hammer-on / pull-off
	gkguit2_body	body resonance, 0 = bare strings .. 1 = full body
*/

gkguit2_warm	init .5
gkguit2_ring	init 0
gkguit2_sympa	init 1
gkguit2_slide	init 1
gkguit2_body	init 1

; open strings: E2 A2 D3 G3 B3 E4
giguit2_open[]	fillarray 82.41, 110, 146.83, 196, 246.94, 329.63

gSguit2_out[]	init 64	; Sinstr_out per channel (kept out of the scheduled event, see below)
gaguit2_bus[]		init 64	; strings -> bridge, one bus per channel
gkguit2_alive[]	init 64	; last time each channel's body ran (s, +1 so that 0 = never)
giguit2_claim[]	init 64	; last time a note started a body for this channel (s, +1)
gkguit2_touch[]	init 64	; notes sounding on this channel in this cycle
gkguit2_timeout	init 10	; a body switches off after this long without notes (s)


; one string polarization: delay loop with loss filter, sample by sample
; kt60: decay time of the fundamental, kb: loss filter (0 bright .. .7 dark)
opcode guit2_string, a, akkk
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


	instr guitar2
	$CORDELIA_QUALITIEs

	itie, itiestatus	tie_status

	; character: steel -> nylon (iwn), nylon -> felt (iwf)
	iwarm		= limit(i(gkguit2_warm), 0, 1)
	iwn			= limit(iwarm * 2, 0, 1)
	iwf			= limit(iwarm * 2 - 1, 0, 1)

; once per phrase: how and where the string is plucked (skipped when tied)
tigoto SKIP_I
	; the same pluck in every channel: values from the note, not random:i
	iseed		= times:i() * 7.31 + icps * .0173
	ih1			= frac(abs(sin(iseed * 12.9898) * 43758.5453))
	ih2			= frac(abs(sin(iseed * 78.233) * 24634.6345))
	ih3			= frac(abs(sin(iseed * 39.425) * 51337.1371))
	; pluck point from the bridge: steel near the bridge, nylon over the
	; soundhole, felt further still (rounder, less nasal)
	ibeta		= .1 + .05 * iwn + .05 * iwf + .1 * ih1
	iangle		= .55 + .3 * ih2		; share of the vertical polarization
	; the two polarizations beat less on nylon and felt
	ipolh		= cent((.4 + ih3) * (1 - .5 * iwn - .3 * iwf))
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
	ialive		= i(gkguit2_alive, ibus)
	if ialive < inow - .5 && giguit2_claim[ibus] < inow - .5 then
		giguit2_claim[ibus] = inow
		; held (-1) with its own fractional number per channel: two held notes
		; with the same number would be tied into one, and a long positive
		; duration would keep a rendered score running long after its end
		; (no string in this event: Csound drops the fraction of a named
		; instrument number when the event carries a string)
		gSguit2_out[ibus] = Sinstr_out
		schedule nstrnum("guitar2_body") + (ibus + 1) / 1000, 0, -1, 0, 1, ich
	endif

	islide		= i(gkguit2_slide)
	isemi		= abs(12 * log2(icps / icps_last))
	igl			= min(.03 + .012 * isemi, idur * .5) ; slide time, set to idur for full-length glissandi

	; the pluck: pick-bright steel, round flesh (nylon), soft felt pad
	icut_s		= 700 + 9000 * idyn ^ 1.5
	; flesh and felt soften the pluck, but never below the note itself
	icut_n		= max(500 + 3000 * idyn ^ 1.5, icps * 4)
	icut_f		= max(300 + 900 * idyn ^ 1.5, icps * 2.5)
	icut		= iwf > 0 ? icut_n + (icut_f - icut_n) * iwf : icut_s + (icut_n - icut_s) * iwn
	ipl_s		= .002 + .006 * (1 - idyn)
	ipl_n		= .004 + .008 * (1 - idyn)
	ipl_f		= .010 + .010 * (1 - idyn)
	ipl			= iwf > 0 ? ipl_n + (ipl_f - ipl_n) * iwf : ipl_s + (ipl_n - ipl_s) * iwn
	; a longer pluck carries more energy: keep the level
	iexc		= (.4 + .6 * idyn) * sqrt(ipl_s / ipl)

	if itiestatus == -1 || itiestatus == 0 then
		; PLUCK (a felt pad is a slow half-cosine, not a sharp edge)
		kcps_line	init icps
		aexcenv		cosseg 0, ipl * .3, 1, ipl * .7, 0, 1, 0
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
	aexc		= butlp(butlp(anz, icut), icut) * aexcenv * iexc
	; pluck position: the harmonics with a node there are missing
	aexc		= aexc - delay(aexc, ibeta / icps)

	; character follows live from here
	kwarm		= limit(gkguit2_warm, 0, 1)
	kwn			= limit(kwarm * 2, 0, 1)
	kwf			= limit(kwarm * 2 - 1, 0, 1)

	; finger on the string for the written duration, then it lifts and mutes
	krel		= ((itiestatus == -1 || itiestatus == 2) && knote_t >= idur) ? 1 : 0
	; nylon rings about half as long as steel, felt-damped strings shorter still
	kt60on		= (1.5 + 8 * (82 / kcps_line) ^ .7) * (1 - .5 * kwn) * (1 - .45 * kwf)
	kt60off		= .1 + .15 * (82 / kcps_line) ^ .5
	kt60		= (krel == 1 && gkguit2_ring < .5) ? min(kt60off, kt60on) : kt60on
tigoto SKIP_P
	; smoothed, and not restarted on ties (from 0 it would kill the string)
	kt60s		portk kt60, .015
SKIP_P:
	; loss filter: nylon and felt lose their highs much faster
	kb			= limit(.35 * (82 / kcps_line) ^ .5 * (1 + .6 * kwn + .25 * kwf), .05, .4 + .3 * kwarm)

tigoto SKIP_S
	av			guit2_string aexc * iangle, kcps_line, kt60s * .75, kb
	ah			guit2_string aexc * (1 - iangle), kcps_line * ipolh, kt60s * 1.25, kb * .8
SKIP_S:
	astr		= av + ah * .8

	; finger squeak while sliding (wound nylon squeaks too, felt hardly)
	kspeed		= abs(log2(kcps_line / kprev)) * kr
	kprev		= kcps_line
	asq			= butbp(anz, 1600 + 600 * kspeed, 1000) * limit(kspeed * .02, 0, .02) * (1 - .7 * kwf)

	gaguit2_bus[ibus] = gaguit2_bus[ibus] + astr * .5 + asq
	gkguit2_touch[ibus] = 1

	; off once released and silent
	krms		rms astr
	if krel == 1 && krms < ampdbfs(-90) then
		turnoff
	endif
	endin


; p5 idyn, p6 ich (as loki_release); Sinstr_out comes from gSguit2_out
	instr guitar2_body
idyn		init p5
ich			init p6
Sinstr_out	= gSguit2_out[p6 % 64]
idur		init p3
ibus		= ich % 64
imic		= 1 + .002 * ((ich % 2) * 2 - 1)	; each channel hears the body from a slightly different place

kwarm		= limit(gkguit2_warm, 0, 1)
kwn			= limit(kwarm * 2, 0, 1)
kwf			= limit(kwarm * 2 - 1, 0, 1)

abridge		= gaguit2_bus[ibus]
gaguit2_bus[ibus] = 0

; SYMPATHY: the open strings, excited by the bridge (padded strings: less)
ksym		= gkguit2_sympa * .0015 * (1 - .6 * kwf)
as1			streson abridge * ksym, giguit2_open[0], 10 ^ (-3 / (giguit2_open[0] * 6))
as2			streson abridge * ksym, giguit2_open[1], 10 ^ (-3 / (giguit2_open[1] * 6))
as3			streson abridge * ksym, giguit2_open[2], 10 ^ (-3 / (giguit2_open[2] * 6))
as4			streson abridge * ksym, giguit2_open[3], 10 ^ (-3 / (giguit2_open[3] * 5))
as5			streson abridge * ksym, giguit2_open[4], 10 ^ (-3 / (giguit2_open[4] * 5))
as6			streson abridge * ksym, giguit2_open[5], 10 ^ (-3 / (giguit2_open[5] * 4))
asym		= butlp(as1 + as2 + as3 + as4 + as5 + as6, 4000 - 1500 * kwarm)
abridge		+= asym

; BODY: resonances in series on the string signal (peaks, no phase
; cancellation between them): air (A0), top plate, higher wood modes
; each: frequency, boost in dB, bandwidth in Hz
; nylon and felt: the upper modes are softer
khigh		= 1 - .5 * kwn - .3 * kwf
adirect		buthp abridge, 70
abody		= adirect
abody		eqfil abody, 98 * imic, 25, ampdb(6 * gkguit2_body)
abody		eqfil abody, 204 * imic, 14, ampdb(4.5 * gkguit2_body)
abody		eqfil abody, 228 * imic, 16, ampdb(3.5 * gkguit2_body)
abody		eqfil abody, 390 * imic, 25, ampdb(4 * gkguit2_body)
abody		eqfil abody, 460 * imic, 28, ampdb(3 * gkguit2_body)
abody		eqfil abody, 552 * imic, 30, ampdb(2.5 * gkguit2_body)
abody		eqfil abody, 650 * imic, 35, ampdb(2.5 * gkguit2_body)
abody		eqfil abody, 785 * imic, 45, ampdb(2 * gkguit2_body)
abody		eqfil abody, 1010 * imic, 60, ampdb(2 * gkguit2_body * khigh)
abody		eqfil abody, 1240 * imic, 80, ampdb(1.8 * gkguit2_body * khigh)
abody		eqfil abody, 1600 * imic, 110, ampdb(1.5 * gkguit2_body * khigh)
abody		eqfil abody, 2050 * imic, 160, ampdb(1.2 * gkguit2_body * khigh)
aout		= abody * .7
aout		*= 1.5 * ampdb(4.4 * kwn + 3.9 * kwf)	; level after the softer body, same loudness at every warmth
; top end: steel +2 dB of air, nylon -2 dB, felt -4 dB
aout		pareq aout, 5000, ampdb(2 - 4 * kwn - 2 * kwf), .7, 2

; LO-FI TAPE (felt side): wow, warm saturation, rolled-off top, hiss
; wow: ~5 cents at .4 Hz with a slower drift, the same in every channel
kwow		= kwf * (.0011 * sin(2 * $M_PI * .4 * times:k()) + .0006 * sin(2 * $M_PI * .13 * times:k()))
atape		vdelay3 aout, (.006 + kwow) * 1000, 20
aout		= aout + (atape - aout) * kwf
; saturation: a little second-harmonic warmth, level kept
kdrv		= 1 + 1.2 * kwf
asat		= tanh(aout * kdrv + .05 * kwf) - tanh(.05 * kwf)
aout		= aout + (asat / kdrv - aout) * kwf
; top roll-off: 18 kHz (steel) down to 6 kHz (felt)
aout		butlp aout, 18000 * (1 - kwf) + 6000 * kwf

; switch off after gkguit2_timeout without notes, once the resonance has gone
ksilent		init 0
if gkguit2_touch[ibus] == 1 then
	ksilent	= 0
else
	ksilent	+= 1 / kr
endif
gkguit2_touch[ibus] = 0
gkguit2_alive[ibus] = times:k() + 1
krms		rms aout
if ksilent > gkguit2_timeout && krms < ampdbfs(-100) then
	gkguit2_alive[ibus] = 0
	turnoff
endif

; tape hiss, only while the guitar plays (fades 2 s after the last note)
khiss		portk (ksilent < 2 ? 1 : 0), .5
aout		+= butbp(rand:a(1, .37), 6000, 6000) * ampdbfs(-62) * kwf * khiss

aenv		init 1
	$CORDELIA_OUT
	endin
