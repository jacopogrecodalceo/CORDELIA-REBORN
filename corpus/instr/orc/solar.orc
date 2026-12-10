/* 
~inizio ottobre
ho visto solaris, risorge l'interesse sovietico
*/

gisolar_synths[] fillarray \
							gisine, 	1,\
							gisaw, 	3/2,\
							gitri, 	2,\
							gisaw, 	1/2,\
							gisine, 	4,\
							gitri, 	4/5

gisolar_len	init lenarray(gisolar_synths) / 2

	instr solar
Sinstr init "solar_instr"
	$CORDELIA_QUALITIEs

idx init 0
while idx < gisolar_len do

	idx_wave 	init idx*2
	idx_ratio 	init idx+1

	iratio	init gisolar_synths[idx_ratio]
	iwave		init gisolar_synths[idx_wave]

	ionset	init (idur*idx)/gisolar_len/12

	idyn		init idyn
	icps		init icps*iratio

				schedule Sinstr, ionset, idur, idyn, ienv, icps, ich, Sinstr_out, iwave
	idx += 1
od	

	turnoff
	endin


	instr solar_instr
	$CORDELIA_QUALITIEs
iatk init .005
if idur > 1.5 then
	iatk	init .045 + (1 - idyn) * .375	; the length isn't known yet: soft = slower
endif
	$CORDELIA_RELEASE
	$CORDELIA_ENV(
		aenv cossegr 0, .05, 1, idur/2, .5, (idur/2)-.05, .35, irel, 0
	)

iwave       init p9

; frequency modulation (slow breathing)
kfreq_mod   randh 20, 0.1
kfreq       = icps + kfreq_mod

; amplitude pulse
kam         oscil3 .35, .05, gisine

; basic sound
ain         oscil3 .45 + kam, kfreq, iwave

; filtering
kcf         randh 9000, .15
ain         diode_ladder ain, 400+abs(kcf)*idyn, cosseg(1/12, idur, 1/4) * 15

arev        reverb zdf_ladder(ain, 12000, 3.5), .85
aout        sum ain, arev * .35

	$CORDELIA_OUT
	endin
