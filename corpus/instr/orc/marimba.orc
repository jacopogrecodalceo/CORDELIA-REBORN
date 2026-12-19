/*
	marimba.orc — sampled marimba, ariel basis

	marimba			score instrument: decides what the mallets do
	marimba_hit		one mallet stroke (p4 cps, p5 idyn, p6 ich, p7 Sinstr_out,
						p8 time until the written note ends)
	marimba_out		one per channel, started by the first note: all strokes
						of the channel through one limiter (chords and rolls
						add up; a limiter on each stroke alone cannot stop that)

	single notes		one stroke; the bar rings out (a marimba has no damper)
	long notes		rolled, as a marimbist sustains: alternating mallets,
						a little uneven, from gkmarimba_rollmin seconds on
	tied notes		the roll continues through the tie; a tie to a new pitch
						rolls on the new bar (a marimba cannot glide)
	same bar again	the previous stroke gives way, so rolls do not pile up
	dynamics			one sample layer: the mallet hardness is a filter
						(soft = dark, loud = bright); ~12 dB of level range,
						with a soft limiter against clipping

	SETTINGS you can change live:
	gkmarimba_roll		1 = long and tied notes are rolled, 0 = single strokes
	gkmarimba_rollmin	notes from this long (s) are rolled
	gkmarimba_rollrate	strokes per second in a roll
	gkmarimba_mute		0 = bars ring out, 1 = muted at the end of the written note
	gkmarimba_mallet	0 = soft yarn (dark, round, no click)
						.5 = medium (default)
						1 = hard (bright, sharp attack, stick click)
						read at each stroke: change it between notes or phrases
*/

; N.B. Path without the last slash / !!!
gSmarimba_path		init "/Users/j/Documents/PROJECTs/CORDELIA/_INSTR/sonvs/samps-marimba"

gkmarimba_roll		init 1
gkmarimba_rollmin	init .6
gkmarimba_rollrate	init 14
gkmarimba_mute		init 0
gkmarimba_mallet	init .5

; files Mar_C5.wav (MIDI 48) .. Mar_B8.wav (MIDI 95)
gSmarimba_names[]	fillarray "C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"
gkmarimba_strike[]	init 128 * 64	; strokes per bar and channel

gSmarimba_out[]	init 64	; Sinstr_out per channel (kept out of the scheduled event, see below)
gamarimba_bus[]		init 64	; strokes -> output, one bus per channel
gkmarimba_alive[]	init 64	; last time each channel's output ran (s, +1)
gimarimba_claim[]	init 64	; last time a note started an output (s, +1)
gkmarimba_touch[]	init 64	; strokes sounding on this channel in this cycle
gkmarimba_timeout	init 10	; an output switches off after this long silent (s)


	instr marimba
	$CORDELIA_QUALITIEs

	itie, itiestatus	tie_status

tigoto SKIP_I
	icps_last	init 0
	khand		init 0
	kcount		init 0
	; the same roll in every channel: values from the note, not random:i
	iseed		= frac(abs(sin((times:i() * 7.31 + icps * .0173) * 12.9898) * 43758.5453))
SKIP_I:

	; start this channel's output if it isn't running (the claim stops the
	; notes of a chord, all starting in the same cycle, from starting one each)
	ibus		= ich % 64
	inow		= times:i() + 1
	if i(gkmarimba_alive, ibus) < inow - .5 && gimarimba_claim[ibus] < inow - .5 then
		gimarimba_claim[ibus] = inow
		; held (-1) with its own fractional number per channel: two held notes
		; with the same number would be tied into one, and a long positive
		; duration would keep a rendered score running long after its end
		; (no string in this event: Csound drops the fraction of a named
		; instrument number when the event carries a string)
		gSmarimba_out[ibus] = Sinstr_out
		schedule nstrnum("marimba_out") + (ibus + 1) / 1000, 0, -1, 0, 1, ich
	endif

	; a new bar: a single note, the start of a tie, or a tie to a new pitch
	inew		= (itiestatus <= 0 || abs(12 * log2(icps / icps_last)) > .5) ? 1 : 0
	icps_last	= icps
	; time until the written note ends (ties: open until their last note)
	iend		= (itiestatus == -1 || itiestatus == 2) ? idur : 1000
	iroll		= (i(gkmarimba_roll) > .5 && (idur >= i(gkmarimba_rollmin) || itiestatus >= 0)) ? 1 : 0

	if iroll == 0 then
		if inew == 1 then
			schedule "marimba_hit", 0, 10, icps, idyn, ich, Sinstr_out, iend
		endif
	else
		; ROLL: alternating mallets, the rate breathing a little, the second
		; hand slightly softer and late, every stroke a little different
		krate	= gkmarimba_rollrate * (1 + .06 * sin(2 * $M_PI * .7 * timeinsts() + iseed * 6))
		ktrig	metro krate
		if ktrig == 1 && timeinsts() < idur - .02 then
			kcount	+= 1
			khand	= 1 - khand
			kvar	= frac(abs(sin((kcount + iseed * 100) * 12.9898) * 43758.5453))
			; the strokes overlap: each sits under the written dynamic so
			; that the roll sounds at about the level of a single stroke
			kd		= idyn * .5 * (khand == 1 ? 1 : .9) * (.9 + .2 * kvar)
			kdel	= khand == 1 ? 0 : .006 * kvar
			schedulek "marimba_hit", kdel, 10, icps, kd, ich, Sinstr_out, iend - timeinsts()
		endif
	endif
	endin


	instr marimba_hit
icps		init p4
idyn		init p5
ich			init p6
Sinstr_out	init p7
iend		init p8

inote		= 69 + 12 * log2(icps / A4)
iroot		= limit(round(inote), 48, 95)
Spath		sprintf "%s/Mar_%s%i.wav", gSmarimba_path, gSmarimba_names[iroot % 12], int(iroot / 12) + 1
iratio		= icps / (A4 * 2 ^ ((iroot - 69) / 12))

if filevalid(Spath) == 0 then
	prints "marimba: no sample %s\n", Spath
	turnoff
endif
ilen		filelen Spath
p3			init (ilen - .115) / iratio
idur		init p3

ains[]		diskin Spath, iratio, .115
	$CORDELIA_SAMP_OUT

; the same bar struck again on this channel: this stroke gives way
istr		= limit(round(inote), 0, 127) + 128 * (ich % 64)
kfirst		init 1
kmine		init 0
if kfirst == 1 then
	gkmarimba_strike[istr] = gkmarimba_strike[istr] + 1
	kmine	= gkmarimba_strike[istr]
	kfirst	= 0
endif
kfade		init 1
if gkmarimba_strike[istr] != kmine then
	kfade	*= exp(-1 / (kr * .05))
endif
; muted by hand at the end of the written note
if gkmarimba_mute > .5 && timeinsts() >= iend then
	kfade	*= exp(-1 / (kr * .04))
endif
if kfade < ampdbfs(-80) then
	turnoff
endif

; MALLET and dynamic (one sample layer, so both shape the sound):
; soft yarn: dark, the attack rounded over a few ms, no click
; hard: bright, an instant attack, the stick's click on top
imal		= limit(i(gkmarimba_mallet), 0, 1)
ires		= frac(abs(sin((icps + idyn) * 78.233) * 24634.6345)) / 9	; as random:i(0, 1/9), same in every channel
kcut		= limit(icps * (2 + 2 * imal) + (5000 + 13000 * imal) * idyn ^ 1.5, 150, 18000)
aout		moogladder2 ain, kcut, ires
iatk		= .009 - .008 * imal
aatk		linseg 0, iatk, 1
anz			rand 1, frac(icps * .0137 + idyn)
aclk		expseg 1, .003, .001, 1, .001
aout		= aout * aatk + buthp(anz, 3500) * aclk * imal ^ 2 * idyn * .08

; level: about 12 dB from the softest to the loudest stroke
igain		= ampdb(-12 + 12 * idyn ^ .7)
aout		*= igain * a(kfade)

gamarimba_bus[ich % 64] = gamarimba_bus[ich % 64] + aout
gkmarimba_touch[ich % 64] = 1
	endin


; p5 idyn, p6 ich (as loki_release); Sinstr_out comes from gSmarimba_out
	instr marimba_out
idyn		init p5
ich			init p6
Sinstr_out	= gSmarimba_out[p6 % 64]
idur		init p3
ibus		= ich % 64

abus		= gamarimba_bus[ibus]
gamarimba_bus[ibus] = 0

; make-up gain, then a limiter: above -6 dB it compresses gently, from
; -2 dB it holds (5 ms look-ahead), a soft clip as the last safety
aout		= abus * 1.5
aout		compress2 aout, aout, -90, -6, -2, 20, .001, .08, .005
aout		= tanh(aout * 1.05) * .95

; switch off after gkmarimba_timeout without strokes, once silent
ksilent		init 0
if gkmarimba_touch[ibus] == 1 then
	ksilent	= 0
else
	ksilent	+= 1 / kr
endif
gkmarimba_touch[ibus] = 0
gkmarimba_alive[ibus] = times:k() + 1
if ksilent > gkmarimba_timeout && rms(aout) < ampdbfs(-100) then
	gkmarimba_alive[ibus] = 0
	turnoff
endif

aenv		init 1
	$CORDELIA_OUT
	endin
