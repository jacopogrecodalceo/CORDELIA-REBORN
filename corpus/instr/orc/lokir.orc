; N.B. Path without the last slash / !!!
; lokir from abjad-lilypond session 3
#define lokir_release_atk	#.005#

gSlokir_path 	init "/Users/j/Documents/PROJECTs/CORDELIA/_INSTR/sonvs/samps-loki"
gilokir_mecha	init 1

gilokir_harm_delay_div[] fillarray 9, 12, 21, 24, 32
gilokir_harm_delay_div_len lenarray gilokir_harm_delay_div

gilokir_echoes_div[] 		fillarray 1/4, 1/2, 1, 2, 3
gilokir_echoes_div_len 	lenarray gilokir_echoes_div

gScordelia_loki_irs[]      fillarray "/Users/j/Documents/RESEARCH/IR-SYNTHESIS/piano-body-harmonic-ch1.wav",  "/Users/j/Documents/RESEARCH/IR-SYNTHESIS/piano-body-harmonic-ch2.wav"
gicordelia_loki_irs_len    lenarray gScordelia_loki_irs
gilokir_ir_size	init 4096
	opcode cordelia_loki_ir, a, ak
	ain, kwet xin

idel		init (ksmps < gilokir_ir_size ? gilokir_ir_size + ksmps : gilokir_ir_size)/sr   ; latency of pconvolve opcode
kcount	init    idel*kr

; SELECT THE FILE BASED ON CHANNELs
ich init 0
until ich > nchnls do
	Sir = gScordelia_loki_irs[ich%gicordelia_loki_irs_len]
	prints Sir
	ich += 1
od

; since we are using a soundin [instead of in] we can do a kind of "look ahead"
; without output, creating zero-latency  by looping during one k-pass
loop:
	aconv 	pconvolve kwet*ain/13, Sir, gilokir_ir_size

	ain		delay  (1-kwet)*ain, idel  ; Delay dry signal, to align it with

	kcount = kcount - 1
if kcount > 0 kgoto loop
	aout =  ain + aconv

	xout aout
endop


galokir_res[] init nchnls

	instr lokir
	$CORDELIA_QUALITIEs
	$CORDELIA_RELEASE
	$CORDELIA_ENV(
		aenv cossegr 1, idur, .95, irel, 0
	)

if idur < 1/4 then
	p3 init 1/4
	idur init p3
endif

while icps > 7500 do
	icps /= 2
od

	; IF RANGE DYN
		if      idyn < ampdbfs(-13) then
			Sdyn init "0-30"
		elseif  idyn < ampdbfs(-11) then
			idyn init ampdbfs(-11)
			Sdyn init "31-60"
		elseif  idyn < ampdbfs(-9) then
			idyn init ampdbfs(-9)
			Sdyn init "61-90"
		elseif	idyn < ampdbfs(-5) then
			idyn init ampdbfs(-5)
			Sdyn init "91-110"
		else
			Sdyn init "111-127"
		endif

	inote = 69 + 12 * log2(icps / A4)
	; IF IN RANGE:
		if inote <= 11 && inote > 0 then
				irootnote = 9
				Snote_name init "A-1"
		elseif inote <= 14 && inote > 11 then
				irootnote = 12
				Snote_name init "C0"
		elseif inote <= 17 && inote > 14 then
				irootnote = 15
				Snote_name init "Eb0"
		elseif inote <= 20 && inote > 17 then
				irootnote = 18
				Snote_name init "Gb0"
		elseif inote <= 23 && inote > 20 then
				irootnote = 21
				Snote_name init "A0"
		elseif inote <= 26 && inote > 23 then
				irootnote = 24
				Snote_name init "C1"
		elseif inote <= 29 && inote > 26 then
				irootnote = 27
				Snote_name init "Eb1"
		elseif inote <= 32 && inote > 29 then
				irootnote = 30
				Snote_name init "Gb1"
		elseif inote <= 35 && inote > 32 then
				irootnote = 33
				Snote_name init "A1"
		elseif inote <= 38 && inote > 35 then
				irootnote = 36
				Snote_name init "C2"
		elseif inote <= 41 && inote > 38 then
				irootnote = 39
				Snote_name init "Eb2"
		elseif inote <= 44 && inote > 41 then
				irootnote = 42
				Snote_name init "Gb2"
		elseif inote <= 47 && inote > 44 then
				irootnote = 45
				Snote_name init "A2"
		elseif inote <= 50 && inote > 47 then
				irootnote = 48
				Snote_name init "C3"
		elseif inote <= 53 && inote > 50 then
				irootnote = 51
				Snote_name init "Eb3"
		elseif inote <= 56 && inote > 53 then
				irootnote = 54
				Snote_name init "Gb3"
		elseif inote <= 59 && inote > 56 then
				irootnote = 57
				Snote_name init "A3"
		elseif inote <= 62 && inote > 59 then
				irootnote = 60
				Snote_name init "C4"
		elseif inote <= 65 && inote > 62 then
				irootnote = 63
				Snote_name init "Eb4"
		elseif inote <= 68 && inote > 65 then
				irootnote = 66
				Snote_name init "Gb4"
		elseif inote <= 71 && inote > 68 then
				irootnote = 69
				Snote_name init "A4"
		elseif inote <= 74 && inote > 71 then
				irootnote = 72
				Snote_name init "C5"
		elseif inote <= 77 && inote > 74 then
				irootnote = 75
				Snote_name init "Eb5"
		elseif inote <= 80 && inote > 77 then
				irootnote = 78
				Snote_name init "Gb5"
		elseif inote <= 83 && inote > 80 then
				irootnote = 81
				Snote_name init "A5"
		elseif inote <= 86 && inote > 83 then
				irootnote = 84
				Snote_name init "C6"
		elseif inote <= 89 && inote > 86 then
				irootnote = 87
				Snote_name init "Eb6"
		elseif inote <= 92 && inote > 89 then
				irootnote = 90
				Snote_name init "Gb6"
		elseif inote <= 127 && inote > 92 then
				irootnote = 96
				Snote_name init "C7"
		endif

	irootnote2cps = A4 * pow(2, (irootnote - 69) / 12)
	iratio = icps / irootnote2cps


	if (ich % 2) == 0 then
		Smics_lateral[]	fillarray "L", "LKey"
	else
		Smics_lateral[]	fillarray "R", "RKey"
	endif

	imax_RR			init 5
	if strcmp(Snote_name, "A2") == 0 then
		imax_RR	init 4
	elseif strcmp(Snote_name, "Eb3") == 0 then
		imax_RR	init 4
	elseif strcmp(Snote_name, "Gb2") == 0 then
		imax_RR	init 4
	elseif strcmp(Snote_name, "Gb1") == 0 then
		imax_RR	init 4
	elseif strcmp(Snote_name, "A3") == 0 then
		imax_RR	init 4
	elseif strcmp(Snote_name, "C4") == 0 then
		imax_RR	init 4
	endif

	index_RR_lateral		init 1 + (floor(icps*idyn) % (imax_RR))

	S_RR_lateral			sprintf "RR%i", index_RR_lateral
	Spath_lateral			sprintf "%s/FP_%s_%s_%s_%s.wav", gSlokir_path, Smics_lateral[(floor(icps) % 2)], Snote_name, Sdyn, S_RR_lateral
	aout_lateral			diskin Spath_lateral, iratio;, iskiptime/1000



	;index_RR_central		init 1 + (floor(icps*idyn*2) % (imax_RR))

	;S_RR_central			sprintf "RR%i", index_RR_central
	S_RR_central			sprintf "RR%i", floor(random(1, imax_RR))
	Spath_central			sprintf "%s/FP_%s_%s_%s_%s.wav", gSlokir_path, "C", Snote_name, Sdyn, S_RR_central
	aout_central			diskin Spath_central, iratio;, iskiptime/1000
	aout						sum aout_lateral, aout_central
	;prints sprintf("%s\n", Spath_lateral)
	;FP_RKey_C4_31-60_RR1
	; RELEASE
	;================================================================
	Spath_release sprintf "%s/KeyNoise_RR%i.wav", gSlokir_path, floor(index_RR_lateral / imax_RR)*7
	schedule "lokir_release", 0, 5, Spath_release, idyn/4, ich, Sinstr_out


	index_RR_release		init 1 + (floor(icps*idyn) % 20)


	if  idyn < ampdbfs(-4) then
		Spath_release sprintf "%s/release_soft_RR%i.wav", gSlokir_path, index_RR_release
	else
		Spath_release sprintf "%s/release_hard_RR%i.wav", gSlokir_path, index_RR_release
	endif
	schedule "lokir_release", idur, idur, Spath_release, idyn*gilokir_mecha, ich, Sinstr_out
	;================================================================

	igain init 1
	igain_limit ampdbfs -30
	if idyn <= igain_limit then
		igain = idyn/igain_limit  ; Simple linear scaling from 0 to 1
		igain limit igain, 0, 1
	endif

	aout /= 4
	aout *= igain

	$CORDELIA_OUT
	galokir_res[ich-1] = galokir_res[ich-1] + aout

	if p8 != 1 && icps < 3500 && idur > 1 then
		ich int ich

		if random:i(0, 10) > 9 && ich == 1 then
			iechoes_index 	init 1
			iechoes_div		init gilokir_echoes_div[random:i(0, gilokir_echoes_div_len)]
			iechoes_max		random 8, 24

			prints "LOKIR ECHOs\n"
			while iechoes_index < iechoes_max do
				iechoes_dyn init idyn/iechoes_index/iechoes_max
				ich init 1
				until ich > nchnls do
					schedule "lokir", idur*iechoes_div*iechoes_index-random:i(-.05, .05), idur*random:i(.75, 1.5), iechoes_dyn, 0, icps, ich, 1, Sinstr_out
					ich += 1
				od
				iechoes_index += 1
			od
		endif

		if random:i(0, 10) > 9.5 && ich == 1 then
			iharm_delay_index 	init 1
			iharm_delay_div		init gilokir_harm_delay_div[random:i(0, gilokir_harm_delay_div_len)]
			iharm_delay_max		random 3, 7
			iharm_delay_dyn_red	random 2, 3
			iharm_delay_oct		pow 2, floor(random(1, 3))

			prints "LOKIR HARM DELAY\n"
			while iharm_delay_index < iharm_delay_max do
				iharm_delay_dyn init idyn/iharm_delay_index/iharm_delay_max/iharm_delay_dyn_red
				ich init 1
				until ich > nchnls do
					schedule "lokir", idur/iharm_delay_div*iharm_delay_index+random:i(-.005, .005)*iharm_delay_index, idur*random:i(1, 3), iharm_delay_dyn, 0, icps/iharm_delay_oct*iharm_delay_index, ich, 1, Sinstr_out
					ich += 1
				od
				iharm_delay_index += 1
			od
		endif
	endif

endin

	instr lokir_release
Spath 		init p4
ilen 			filelen Spath
if p3 > ilen then
	p3 init ilen
endif
idur 			init p3
idyn			init p5
ich			init p6
Sinstr_out 	init p7
aenv			cosseg 0, $lokir_release_atk, 1, idur-$lokir_release_atk*2, 1, $lokir_release_atk, 0

ains[]	diskin Spath, 1+random:i(-.005, .005)
	$CORDELIA_SAMP_OUT
aout 		= ain*idyn
	$CORDELIA_OUT
galokir_res[ich-1] = galokir_res[ich-1] + aout
	endin

	instr lokir_res
ich	init p4
aout	zdf_2pole galokir_res[ich-1], 825+jitter(125, 1/32, 1/64), 1, 1
aout cordelia_loki_ir aout/4, 1
	chnmix aout, sprintf("%s_%i", "mouth", ich)
	endin

indx init 1
until indx > nchnls do
	schedule nstrnum("lokir_res")+indx/1000, 0, -1, indx
	indx += 1
od

	instr lokir_clear
	clear galokir_res
	endin
	schedule "lokir_clear", 0, -1