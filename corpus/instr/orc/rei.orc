/*
	rei.orc — sampled piano

	rei				score instrument: the "finger". Strikes keys, holds them
						while the note lasts, turns tied notes into glissandos
	rei_key			one sampled key: velocity crossfade, round robin, damper
	rei_release	key noise and damper noise (one-shot samples)
	rei_dyn_test	prints how idyn values map to velocities and layers

	SETTINGS you can change live:
	gkrei_pedal		sustain pedal, 0 = up, 1 = down, between = half pedal
	gkrei_gliss		glissando keys: 0 white, 1 black, 2 chromatic
	gkrei_gliss_rate	glissando speed, keys per second
*/

; N.B. Path without the last slash / !!!
#define rei_path 			#"/Users/j/Documents/PROJECTs/CORDELIA/_INSTR/sonvs/samps-loki"#
#define rei_release_atk	#.005#
#define rei_max_RR			#5#

gkrei_pedal		init 0
gkrei_gliss		init 0
gkrei_gliss_rate	init 18

; ---------------------------------------------------------------
; DYNAMICS — the only place to calibrate
; idyn (in dBFS) -> velocity 1..127, linear between the points.
; The default points are the thresholds of the old rei
; (-13 dB = 30, -11 = 60, -9 = 90, -5 = 110), now continuous.
; Run rei_dyn_test to print the map, then move the points.
girei_dyn_db[]	fillarray -24, -13, -11, -9, -5, 0
girei_dyn_vel[]	fillarray   1,  30,  60, 90, 110, 127

; extra gain across the whole velocity range, on top of the natural
; loudness of the sample layers (0 = samples only)
girei_vel_db		init 6
; lateral / central mic balance (0 = lateral only, 1 = central only)
girei_central		init .5
; ---------------------------------------------------------------

; sample layers: name and centre velocity
gSrei_dyn[]		fillarray "0-30", "31-60", "61-90", "91-110", "111-127"
girei_dyn_ctr[]	fillarray 15, 45, 75, 100, 119

; sample roots: every 3 semitones from 9 (A-1) to 90 (Gb6), then 96 (C7)
gSrei_note[]		fillarray "A-1", "C0", "Eb0", "Gb0", "A0", "C1", "Eb1", "Gb1", "A1", "C2", "Eb2", "Gb2", "A2", "C3", "Eb3", "Gb3", "A3", "C4", "Eb4", "Gb4", "A4", "C5", "Eb5", "Gb5", "A5", "C6", "Eb6", "Gb6", "C7"

; shared state between instances
gkrei_until[]		init 128	; a key is held down until this time (s)
gkrei_strike[]	init 128 * 64	; strike counter per key and channel
gkrei_lastrel[]	init 64	; last damper noise per channel (s)


; idyn -> velocity
opcode rei_vel, i, i
	idyn xin
	idb = dbfsamp(max(idyn, 1e-6))
	ilen = lenarray(girei_dyn_db)
	if idb <= girei_dyn_db[0] then
		ivel = girei_dyn_vel[0]
	elseif idb >= girei_dyn_db[ilen-1] then
		ivel = girei_dyn_vel[ilen-1]
	else
		indx = 0
		while idb > girei_dyn_db[indx+1] do
			indx += 1
		od
		ifr = (idb - girei_dyn_db[indx]) / (girei_dyn_db[indx+1] - girei_dyn_db[indx])
		ivel = girei_dyn_vel[indx] + ifr * (girei_dyn_vel[indx+1] - girei_dyn_vel[indx])
	endif
	xout limit(ivel, 1, 127)
endop

; deterministic 0..1 noise: identical in every channel instance
opcode rei_hash, i, i
	ix xin
	xout frac(abs(sin(ix * 12.9898 + 78.233) * 43758.5453))
endop

; is this key in the glissando scale? (0 white, 1 black, 2 chromatic)
opcode rei_inscale, i, ii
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
opcode rei_path, S, SSSi
	Smic, Snote, Sdyn, irr xin
	Spath sprintf "%s/FP_%s_%s_%s_RR%i.wav", $rei_path, Smic, Snote, Sdyn, irr
	while filevalid(Spath) == 0 && irr > 1 do
		irr -= 1
		Spath sprintf "%s/FP_%s_%s_%s_RR%i.wav", $rei_path, Smic, Snote, Sdyn, irr
	od
	xout Spath
endop

; one layer of one key: lateral + central mic, silent if not needed
opcode rei_layer, a, SSiiii
	Smic, Snote, idynindx, irr, iratio, igain xin
	if igain > .001 then
		Slat	rei_path Smic, Snote, gSrei_dyn[idynindx], irr
		Scen	rei_path "C", Snote, gSrei_dyn[idynindx], 1 + (irr + 1) % $rei_max_RR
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
		aout = (alat * (1 - girei_central) + acen * girei_central) * igain
	else
		aout = 0
	endif
	xout aout
endop


; p4 note (midi, may be fractional), p5 cps, p6 idyn, p7 ich, p8 Sinstr_out
; p9 minimum key-down time, p10 key noise gain
	instr rei_key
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
Snote			= gSrei_note[iname]
iratio		= icps / (A4 * 2 ^ ((iroot - 69) / 12))

; velocity -> two neighbour layers, equal-power crossfade
ivel			rei_vel idyn
ilay			= 0
while ilay < 3 && ivel > girei_dyn_ctr[ilay+1] do
	ilay += 1
od
iw				= limit((ivel - girei_dyn_ctr[ilay]) / (girei_dyn_ctr[ilay+1] - girei_dyn_ctr[ilay]), 0, 1)
igain_lo		= cos(iw * $M_PI / 2)
igain_hi		= sin(iw * $M_PI / 2)

; lateral mic as in the old rei
if (ich % 2) == 0 then
	Smics[]	fillarray "L", "LKey"
else
	Smics[]	fillarray "R", "RKey"
endif
Smic			= Smics[floor(icps) % 2]
irr			= 1 + iseed % $rei_max_RR

; duration = length of the (pitch-shifted) sample
Slen			rei_path Smic, Snote, gSrei_dyn[ilay], irr
if filevalid(Slen) == 1 then
	p3 init filelen(Slen) / iratio
else
	p3 init .01
endif
idur			init p3

alo			rei_layer Smic, Snote, ilay, irr, iratio, igain_lo
ahi			rei_layer Smic, Snote, ilay + 1, irr, iratio, igain_hi
aout			= (alo + ahi) * ampdb(girei_vel_db * (ivel - 127) / 127)

; key noise on strike
SkeyNoise	sprintf "%s/KeyNoise_RR%i.wav", $rei_path, 1 + iseed % 7
schedule "rei_release", 0, 10, SkeyNoise, idyn / 6 * inoise, ich, Sinstr_out

; damper noise for this key
if ivel < 100 then
	Srel		sprintf "%s/release_soft_RR%i.wav", $rei_path, 1 + iseed % 20
else
	Srel		sprintf "%s/release_hard_RR%i.wav", $rei_path, 1 + iseed % 20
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
	gkrei_strike[istr] = gkrei_strike[istr] + 1
	kmine		= gkrei_strike[istr]
	kfirst	= 0
endif

kdown			= (timeinsts() < ikeyhold || times:k() < gkrei_until[ikey]) ? 1 : 0
krestruck	= gkrei_strike[istr] != kmine ? 1 : 0

if krestruck == 1 then
	; same string hit again: the old vibration gives way
	kenv		*= exp(-1 / (kr * .08))
elseif kdown == 0 && ihas_damper == 1 && gkrei_pedal < .99 then
	if kdamped == 0 && gkrei_pedal < .5 then
		kdamped	= 1
		if times:k() - gkrei_lastrel[ich % 64] > .03 then
			gkrei_lastrel[ich % 64] = times:k()
			schedulek "rei_release", 0, 2, Srel, idyn / 8 * exp(-timeinsts() / 4), ich, Sinstr_out
		endif
	endif
	; half pedal = slower damping
	kenv		*= exp(-1 / (kr * itau / (1 - gkrei_pedal) ^ 2))
endif

if kenv < ampdbfs(-80) then
	turnoff
endif
aenv			interp kenv
	$CORDELIA_OUT
	endin


	instr rei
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
			schedule "rei_key", 0, 60, inote, icps, idyn, ich, Sinstr_out, idur, 1
		elseif itiestatus == 0 then
			; start of a tie: held by this instance until the tie moves on
			schedule "rei_key", 0, 60, inote, icps, idyn, ich, Sinstr_out, .05, 1
		endif
	else
		; GLISSANDO: every key of the scale between the two notes
		idir			= ikey > ilast ? 1 : -1
		imode			= i(gkrei_gliss)
		inkeys		= 1
		ik				= ilast + idir
		while ik != ikey do
			inkeys += rei_inscale(ik, imode)
			ik += idir
		od
		; real speed, squeezed if the note is too short
		irun			= min(inkeys / i(gkrei_gliss_rate), idur * .85)
		istep			= irun / inkeys
		; dynamics move in dB from the last note to this one
		idb_a			= dbfsamp(max(idyn_last, 1e-6))
		idb_b			= dbfsamp(max(idyn, 1e-6))
		iseed			= times:i() * 100
		icount		= 0
		ik				= ilast + idir
		while ik != ikey do
			if rei_inscale(ik, imode) == 1 then
				icount += 1
				ifr	= icount / inkeys
				ion	= (icount - 1) * istep + rei_hash(iseed + ik) * istep * .2
				idk	= ampdbfs(idb_a + (idb_b - idb_a) * ifr + (rei_hash(iseed - ik) - .5) * 3)
				schedule "rei_key", ion, 60, ik, A4 * 2 ^ ((ik - 69) / 12), idk, ich, Sinstr_out, istep * 1.5, .5
			endif
			ik += idir
		od
		; land on the written note
		schedule "rei_key", (inkeys - 1) * istep, 60, inote, icps, idyn, ich, Sinstr_out, .05, 1
	endif

	inote_last	= inote
	idyn_last	= idyn

	; hold the current key down while this note lasts
	gkrei_until[ikey] = times:k() + 2 * ksmps / sr
	endin


	instr rei_release
Spath 		init p4
ilen 			filelen Spath
if p3 > ilen then
	p3 init ilen
endif
idur 			init p3
idyn			init p5
ich			init p6
Sinstr_out 	init p7
aenv		cosseg 0, $rei_release_atk, 1, idur-$rei_release_atk*2, 1, $rei_release_atk, 0

ains[]	diskin Spath, 1+random:i(-.005, .005)
	$CORDELIA_SAMP_OUT
aout 		= ain*idyn

	$CORDELIA_OUT
	endin


; schedule "rei_dyn_test", 0, 0
	instr rei_dyn_test
idb = -30
while idb <= 0 do
	ivel	rei_vel ampdbfs(idb)
	ilay	= 0
	while ilay < 3 && ivel > girei_dyn_ctr[ilay+1] do
		ilay += 1
	od
	iw	= limit((ivel - girei_dyn_ctr[ilay]) / (girei_dyn_ctr[ilay+1] - girei_dyn_ctr[ilay]), 0, 1)
	Sl	= gSrei_dyn[ilay]
	Sh	= gSrei_dyn[ilay+1]
	prints "idyn %5.1f dB -> vel %5.1f   %s %3d%%  %s %3d%%   extra %5.1f dB\n", idb, ivel, Sl, round(cos(iw*$M_PI/2)^2*100), Sh, round(sin(iw*$M_PI/2)^2*100), girei_vel_db * (ivel - 127) / 127
	idb += 1
od
turnoff
	endin
