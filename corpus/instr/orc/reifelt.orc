/*
	reifelt.orc — sampled piano

	reifelt				score instrument: the "finger". Strikes keys, holds them
						while the note lasts, turns tied notes into glissandos
	reifelt_key			one sampled key: velocity crossfade, round robin, damper,
						loudness curve, velocity brightness, felt
	reifelt_release	key noise and damper noise (one-shot samples)
	reifelt_dyn_test	prints how idyn values map to velocity, layers, gain, tone

	SETTINGS you can change live:
	gkreifelt_pedal		sustain pedal, 0 = up, 1 = down, between = half pedal
	gkreifelt_gliss		glissando keys: 0 white, 1 black, 2 chromatic
	gkreifelt_gliss_rate	glissando speed, keys per second
	gkreifelt_felt		felt strip between hammers and strings, 0 = grand, 1 = full felt
						(read at each strike: held notes keep their felt)
*/

; N.B. Path without the last slash / !!!
#define reifelt_path 			#"/Users/j/Documents/PROJECTs/CORDELIA/_INSTR/sonvs/samps-loki"#
#define reifelt_release_atk	#.005#
#define reifelt_max_RR			#5#

gkreifelt_pedal		init 0
gkreifelt_gliss		init 0
gkreifelt_gliss_rate	init 18
gkreifelt_felt		init 0

; ---------------------------------------------------------------
; DYNAMICS — the only place to calibrate
; idyn (in dBFS) -> velocity 1..127, linear between the points.
; Wider than the old map (-24..0): the soft end now has room.
; Run reifelt_dyn_test to print the map, then move the points.
gireifelt_dyn_db[]	fillarray -40, -28, -18, -11, -5, 0
gireifelt_dyn_vel[]	fillarray   1,  15,  40,  75, 110, 127

; LOUDNESS added across the velocity range, on top of the natural
; loudness of the sample layers. vel 1 = -gireifelt_range dB, vel 127 = 0 dB
gireifelt_range		init 41.5
; curve of that range: 1 = linear in dB, >1 = more room at the soft end
gireifelt_curve		init 1.5

; TONE: soft strikes keep only the lower harmonics (as a real hammer)
; cutoff at vel 1 = fundamental * gireifelt_dark, fully open at gireifelt_open
gireifelt_dark		init 1.5
gireifelt_open		init 90

; FELT (gkreifelt_felt = 1): level drop, darker tone, softer attack
gireifelt_felt_db	init 8		; dB
gireifelt_felt_oct	init 2.5		; octaves of cutoff removed
gireifelt_felt_atk	init .012	; s of attack softening

; lateral / central mic balance (0 = lateral only, 1 = central only)
gireifelt_central		init .5
; ---------------------------------------------------------------

; sample layers: name and centre velocity
gSreifelt_dyn[]		fillarray "0-30", "31-60", "61-90", "91-110", "111-127"
gireifelt_dyn_ctr[]	fillarray 15, 45, 75, 100, 119

; sample roots: every 3 semitones from 9 (A-1) to 90 (Gb6), then 96 (C7)
gSreifelt_note[]		fillarray "A-1", "C0", "Eb0", "Gb0", "A0", "C1", "Eb1", "Gb1", "A1", "C2", "Eb2", "Gb2", "A2", "C3", "Eb3", "Gb3", "A3", "C4", "Eb4", "Gb4", "A4", "C5", "Eb5", "Gb5", "A5", "C6", "Eb6", "Gb6", "C7"

; shared state between instances
gkreifelt_until[]		init 128	; a key is held down until this time (s)
gkreifelt_strike[]	init 128 * 64	; strike counter per key and channel
gkreifelt_lastrel[]	init 64	; last damper noise per channel (s)


; idyn -> velocity
opcode reifelt_vel, i, i
	idyn xin
	idb = dbfsamp(max(idyn, 1e-6))
	ilen = lenarray(gireifelt_dyn_db)
	if idb <= gireifelt_dyn_db[0] then
		ivel = gireifelt_dyn_vel[0]
	elseif idb >= gireifelt_dyn_db[ilen-1] then
		ivel = gireifelt_dyn_vel[ilen-1]
	else
		indx = 0
		while idb > gireifelt_dyn_db[indx+1] do
			indx += 1
		od
		ifr = (idb - gireifelt_dyn_db[indx]) / (gireifelt_dyn_db[indx+1] - gireifelt_dyn_db[indx])
		ivel = gireifelt_dyn_vel[indx] + ifr * (gireifelt_dyn_vel[indx+1] - gireifelt_dyn_vel[indx])
	endif
	xout limit(ivel, 1, 127)
endop

; velocity (+ felt) -> gain in dB
opcode reifelt_gain, i, ii
	ivel, ifelt xin
	xout -gireifelt_range * (1 - (ivel - 1) / 126) ^ gireifelt_curve - gireifelt_felt_db * ifelt
endop

; velocity (+ felt) -> lowpass cutoff in Hz for this fundamental
opcode reifelt_cut, i, iii
	ivel, icps, ifelt xin
	ix = limit((ivel - 1) / (gireifelt_open - 1), 0, 1)
	ilo = min(icps * gireifelt_dark, 18000)
	xout ilo * (18000 / ilo) ^ ix * 2 ^ (-gireifelt_felt_oct * ifelt)
endop

; deterministic 0..1 noise: identical in every channel instance
opcode reifelt_hash, i, i
	ix xin
	xout frac(abs(sin(ix * 12.9898 + 78.233) * 43758.5453))
endop

; is this key in the glissando scale? (0 white, 1 black, 2 chromatic)
opcode reifelt_inscale, i, ii
	ikey, imode xin
	ipc = ikey % 12
	iblack = (ipc == 1 || ipc == 3 || ipc == 6 || ipc == 8 || ipc == 10) ? 1 : 0
	if imode == 0 then
		iin = 1 - iblack
	elseif imode == 1 then
		iin = iblack
	else
		iin = 1
	endif
	xout iin
endop

; sample path, falling back to a lower round robin if the file is missing
opcode reifelt_path, S, SSSi
	Smic, Snote, Sdyn, irr xin
	Spath sprintf "%s/FP_%s_%s_%s_RR%i.wav", $reifelt_path, Smic, Snote, Sdyn, irr
	while filevalid(Spath) == 0 && irr > 1 do
		irr -= 1
		Spath sprintf "%s/FP_%s_%s_%s_RR%i.wav", $reifelt_path, Smic, Snote, Sdyn, irr
	od
	xout Spath
endop

; one layer of one key: lateral + central mic, silent if not needed
opcode reifelt_layer, a, SSiiii
	Smic, Snote, idynindx, irr, iratio, igain xin
	if igain > .001 then
		Slat	reifelt_path Smic, Snote, gSreifelt_dyn[idynindx], irr
		Scen	reifelt_path "C", Snote, gSreifelt_dyn[idynindx], 1 + (irr + 1) % $reifelt_max_RR
		if filevalid(Slat) == 1 then
			alat	diskin Slat, iratio
		else
			alat = 0
		endif
		if filevalid(Scen) == 1 then
			acen	diskin Scen, iratio
		else
			acen = 0
		endif
		aout = (alat * (1 - gireifelt_central) + acen * gireifelt_central) * igain
	else
		aout = 0
	endif
	xout aout
endop


; p4 note (midi, may be fractional), p5 cps, p6 idyn, p7 ich, p8 Sinstr_out
; p9 minimum key-down time, p10 key noise gain
	instr reifelt_key
inote			init p4
icps			init p5
idyn			init p6
ich			init p7
Sinstr_out	init p8
ikeyhold			init p9
inoise		init p10
ikey			= limit(round(inote), 0, 127)
iseed			= floor(times:i() * 1000) + ikey * 7

; nearest sample root (pitch shift of one semitone at most below C7)
if inote > 92 then
	iroot = 96
	iname = 28
else
	iname = round((limit(inote, 9, 90) - 9) / 3)
	iroot = 9 + 3 * iname
endif
Snote			= gSreifelt_note[iname]
iratio		= icps / (A4 * 2 ^ ((iroot - 69) / 12))

; velocity -> two neighbour layers, equal-power crossfade
ivel			reifelt_vel idyn
ilay			= 0
while ilay < 3 && ivel > gireifelt_dyn_ctr[ilay+1] do
	ilay += 1
od
iw				= limit((ivel - gireifelt_dyn_ctr[ilay]) / (gireifelt_dyn_ctr[ilay+1] - gireifelt_dyn_ctr[ilay]), 0, 1)
igain_lo		= cos(iw * $M_PI / 2)
igain_hi		= sin(iw * $M_PI / 2)

; felt, loudness, brightness: fixed at the strike
ifelt			= limit(i(gkreifelt_felt), 0, 1)
igain			reifelt_gain ivel, ifelt
icut			reifelt_cut ivel, icps, ifelt
iatk			= .001 + gireifelt_felt_atk * ifelt

; lateral mic as in the old reifelt
if (ich % 2) == 0 then
	Smics[]	fillarray "L", "LKey"
else
	Smics[]	fillarray "R", "RKey"
endif
Smic			= Smics[floor(icps) % 2]
irr			= 1 + iseed % $reifelt_max_RR

; duration = length of the (pitch-shifted) sample
Slen			reifelt_path Smic, Snote, gSreifelt_dyn[ilay], irr
if filevalid(Slen) == 1 then
	p3 init filelen(Slen) / iratio
else
	p3 init .01
endif
idur			init p3

alo			reifelt_layer Smic, Snote, ilay, irr, iratio, igain_lo
ahi			reifelt_layer Smic, Snote, ilay + 1, irr, iratio, igain_hi
aout			= (alo + ahi) * ampdb(igain)
if icut < min(16000, sr * .45) then
	aout		butterlp aout, icut
endif
aatk			linseg 0, iatk, 1
aout			*= aatk

; key noise on strike (the felt muffles it too)
SkeyNoise	sprintf "%s/KeyNoise_RR%i.wav", $reifelt_path, 1 + iseed % 7
schedule "reifelt_release", 0, 10, SkeyNoise, idyn / 6 * inoise * (1 - .6 * ifelt), ich, Sinstr_out

; damper noise for this key
if ivel < 100 then
	Srel		sprintf "%s/release_soft_RR%i.wav", $reifelt_path, 1 + iseed % 20
else
	Srel		sprintf "%s/release_hard_RR%i.wav", $reifelt_path, 1 + iseed % 20
endif

; DAMPER --------------------------------------------------------
; bass strings take longer to stop; the top keys have no damper
ihas_damper	= inote <= 89 ? 1 : 0
itau			= .015 + .15 * ((108 - limit(inote, 21, 108)) / 87) ^ 2 ; A0 -40 dB in .75 s, C4 in .2 s
istr			= ikey + 128 * (ich % 64)

kenv			init 1
kdamped		init 0
kfirst		init 1
kmine			init 0
if kfirst == 1 then
	gkreifelt_strike[istr] = gkreifelt_strike[istr] + 1
	kmine		= gkreifelt_strike[istr]
	kfirst	= 0
endif

kdown			= (timeinsts() < ikeyhold || times:k() < gkreifelt_until[ikey]) ? 1 : 0
krestruck	= gkreifelt_strike[istr] != kmine ? 1 : 0

if krestruck == 1 then
	; same string hit again: the old vibration gives way
	kenv		*= exp(-1 / (kr * .08))
elseif kdown == 0 && ihas_damper == 1 && gkreifelt_pedal < .99 then
	if kdamped == 0 && gkreifelt_pedal < .5 then
		kdamped	= 1
		if times:k() - gkreifelt_lastrel[ich % 64] > .03 then
			gkreifelt_lastrel[ich % 64] = times:k()
			schedulek "reifelt_release", 0, 2, Srel, idyn / 8 * exp(-timeinsts() / 4), ich, Sinstr_out
		endif
	endif
	; half pedal = slower damping
	kenv		*= exp(-1 / (kr * itau / (1 - gkreifelt_pedal) ^ 2))
endif

if kenv < ampdbfs(-80) then
	turnoff
endif
aenv			interp kenv
	$CORDELIA_OUT
	endin


	instr reifelt
	$CORDELIA_QUALITIEs

	itie, itiestatus	tie_status
	inote			= 69 + 12 * log2(icps / A4)
	ikey			= limit(round(inote), 0, 127)

tigoto SKIP_I
	inote_last	init inote
	idyn_last	init idyn
SKIP_I:

	ilast			= round(inote_last)

	if itiestatus == -1 || itiestatus == 0 || ikey == ilast then
		; single note, start of a tie, or a tie on the same key
		if itiestatus == -1 then
			; single note: the finger stays down for exactly the written duration
			schedule "reifelt_key", 0, 60, inote, icps, idyn, ich, Sinstr_out, idur, 1
		elseif itiestatus == 0 then
			; start of a tie: held by this instance until the tie moves on
			schedule "reifelt_key", 0, 60, inote, icps, idyn, ich, Sinstr_out, .05, 1
		endif
	else
		; GLISSANDO: every key of the scale between the two notes
		idir			= ikey > ilast ? 1 : -1
		imode			= i(gkreifelt_gliss)
		inkeys		= 1
		ik				= ilast + idir
		while ik != ikey do
			inkeys += reifelt_inscale(ik, imode)
			ik += idir
		od
		; real speed, squeezed if the note is too short
		irun			= min(inkeys / i(gkreifelt_gliss_rate), idur * .85)
		istep			= irun / inkeys
		; dynamics move in dB from the last note to this one
		idb_a			= dbfsamp(max(idyn_last, 1e-6))
		idb_b			= dbfsamp(max(idyn, 1e-6))
		iseed			= times:i() * 100
		icount		= 0
		ik				= ilast + idir
		while ik != ikey do
			if reifelt_inscale(ik, imode) == 1 then
				icount += 1
				ifr	= icount / inkeys
				ion	= (icount - 1) * istep + reifelt_hash(iseed + ik) * istep * .2
				idk	= ampdbfs(idb_a + (idb_b - idb_a) * ifr + (reifelt_hash(iseed - ik) - .5) * 3)
				schedule "reifelt_key", ion, 60, ik, A4 * 2 ^ ((ik - 69) / 12), idk, ich, Sinstr_out, istep * 1.5, .5
			endif
			ik += idir
		od
		; land on the written note
		schedule "reifelt_key", (inkeys - 1) * istep, 60, inote, icps, idyn, ich, Sinstr_out, .05, 1
	endif

	inote_last	= inote
	idyn_last	= idyn

	; hold the current key down while this note lasts
	gkreifelt_until[ikey] = times:k() + 2 * ksmps / sr
	endin


	instr reifelt_release
Spath 		init p4
ilen 			filelen Spath
if p3 > ilen then
	p3 init ilen
endif
idur 			init p3
idyn			init p5
ich			init p6
Sinstr_out 	init p7
aenv		cosseg 0, $reifelt_release_atk, 1, idur-$reifelt_release_atk*2, 1, $reifelt_release_atk, 0

ains[]	diskin Spath, 1+random:i(-.005, .005)
	$CORDELIA_SAMP_OUT
aout 		= ain*idyn

	$CORDELIA_OUT
	endin


; schedule "reifelt_dyn_test", 0, 0
; tone column = cutoff for C4 (Hz), "open" = no filter
	instr reifelt_dyn_test
ifelt = limit(i(gkreifelt_felt), 0, 1)
prints "felt %.2f\n", ifelt
idb = -44
while idb <= 0 do
	ivel	reifelt_vel ampdbfs(idb)
	ilay	= 0
	while ilay < 3 && ivel > gireifelt_dyn_ctr[ilay+1] do
		ilay += 1
	od
	iw	= limit((ivel - gireifelt_dyn_ctr[ilay]) / (gireifelt_dyn_ctr[ilay+1] - gireifelt_dyn_ctr[ilay]), 0, 1)
	Sl	= gSreifelt_dyn[ilay]
	Sh	= gSreifelt_dyn[ilay+1]
	igain	reifelt_gain ivel, ifelt
	icut	reifelt_cut ivel, 261.63, ifelt
	if icut < 16000 then
		prints "idyn %5.1f dB -> vel %5.1f   %s %3d%%  %s %3d%%   gain %6.1f dB   tone %6d Hz\n", idb, ivel, Sl, round(cos(iw*$M_PI/2)^2*100), Sh, round(sin(iw*$M_PI/2)^2*100), igain, round(icut)
	else
		prints "idyn %5.1f dB -> vel %5.1f   %s %3d%%  %s %3d%%   gain %6.1f dB   tone   open\n", idb, ivel, Sl, round(cos(iw*$M_PI/2)^2*100), Sh, round(sin(iw*$M_PI/2)^2*100), igain
	endif
	idb += 2
od
turnoff
	endin
