/*
361006
on the train to cleremeont
je redécouvre des patch csound i made and they sound pretty amazin'..
stolen an instrument from "360914-pat_change"
*/

; N.B. Path without the last slash / !!!
gSharps_ph_path 		init "/Users/j/Documents/PROJECTs/CORDELIA/_INSTR/sonvs/samps-harps"
gSharps_ph_quality 	init "nasat"

	instr harps_ph
	$CORDELIA_QUALITIEs
	$CORDELIA_RELEASE
	$CORDELIA_ENV(
		aenv cossegr 1, idur, .95, irel, 0
	)

Sharps_ph_path sprintf "%s/%s", gSharps_ph_path, gSharps_ph_quality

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
Spath sprintf "%s/%i.wav", Sharps_ph_path, irootnote

; RELEASE
;================================================================
Spath_release sprintf "%s/Releases/%i.wav", Sharps_ph_path, irootnote
ionset_release init idur
until ionset_release < 4 do
	ionset_release /= 2
od
schedule "harps_ph_release", ionset_release, idur, Spath_release, 1, ich, Sinstr_out
;================================================================

ains[] diskin Spath, iratio
$CORDELIA_SAMP_OUT
ain	zdf_ladder ain, limit(icps*8+icps*8*idyn, 20, 17500), 10+jitter(4.25, 1/idur, 2/idur)

avib	= lfo(1/12, cosseg(3/8, idur, 3/4+random:i(.05, .05)))*cosseg(0, idur, 1)
avco1	vco2 1/3, icps
avco2	vco2 1/3, icps+random(-.05, .05)
avco	sum avco1, avco2
avco	*= .5+avib

avco	zdf_ladder avco, 150+random:i(0, 16500)*idyn, 10+jitter(4.25, 1/idur, 2/idur)

aout 	sum ain, avco/6
aout	*= 2
	$CORDELIA_OUT
endin

	instr harps_ph_release

Sinstr 		init "harps_ph"
Spath 		init p4
ilen 			filelen Spath
p3 			init ilen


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
