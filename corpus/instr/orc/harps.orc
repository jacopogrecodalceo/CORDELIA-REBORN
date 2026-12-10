; N.B. Path without the last slash / !!!
gSharps_path 		init "/Users/j/Documents/PROJECTs/CORDELIA/_INSTR/sonvs/samps-harps"
gSharps_quality 	init "nasat"

	instr harps
	$CORDELIA_QUALITIEs
	$CORDELIA_RELEASE
	$CORDELIA_ENV(
		aenv cossegr 1, idur, .95, irel, 0
	)

Sharps_path sprintf "%s/%s", gSharps_path, gSharps_quality

	inote = 69 + 12 * log2(icps / A4)

if inote < 28 then
	irootnote init 28
elseif inote > 88 then
	irootnote init 88
else
	irootnote int inote
endif

irootnote2cps = A4 * pow(2, (irootnote - 69) / 12)
iratio = icps / irootnote2cps

;Felt Piano m A6 RR1.wav
;Felt Piano Release D5.wav
Spath sprintf "%s/%i.wav", Sharps_path, irootnote

; RELEASE
;================================================================
Spath_release sprintf "%s/Releases/%i.wav", Sharps_path, irootnote
schedule "harps_release", idur, idur, Spath_release, 1, ich, Sinstr_out
;================================================================

ains[] diskin Spath, iratio
$CORDELIA_SAMP_OUT
aout = ain

	$CORDELIA_OUT
endin

	instr harps_release

Sinstr 		init "harps"
Spath 		init p4
ilen 			filelen Spath

if p3 > ilen then
	p3 init ilen
endif

idur 			init p3
idyn			init p5
ich 			init p6
Sinstr_out 	init p7

aenv cosseg 0, .05, 1, idur-.05*2, 1, .05, 0
ains[] diskin Spath, 1;, iskiptime/1000
	$CORDELIA_SAMP_OUT
aout = ain
	$CORDELIA_OUT
	
	endin
