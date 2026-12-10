/* 
~inizio ottobre
ho visto solar2is, risorge l'interesse sovietico
*/

gisolar2_synths[] fillarray 1, 7/3, 2, 13/3, 26/3, 57/50

/* i 1 0 90 300
i 1 8 90 700
i 1 16 90 900
i 1 24 90 1300
i 1 32 90 2600
i 1 12 90 342 */

gisolar2_len	lenarray gisolar2_synths

	instr solar2
Sinstr init "solar2_instr"
	$CORDELIA_QUALITIEs

idx init 0
while idx < gisolar2_len do

	iratio	init gisolar2_synths[idx]

	ionset	init (idur*idx)/gisolar2_len/3
	until ionset < idur do
		ionset /= 2
	od
	until ionset < 3.5 do
		ionset /= 2
	od

	idyn		init idyn/(idx+1)
	icps		init icps*iratio

				schedule Sinstr, ionset, idur, idyn, ienv, icps, ich, Sinstr_out
	idx += 1
od	

	turnoff
	endin


	instr solar2_instr
	$CORDELIA_QUALITIEs
iatk init .005
if idur > 1.5 then
	iatk	init .045 + (1 - idyn) * .575	; the length isn't known yet: soft = slower
endif
	$CORDELIA_RELEASE
	$CORDELIA_ENV(
		aenv cossegr 0, .05, 1, idur/2, .5, (idur/2)-.05, .35, irel, 0
	)


; frequency modulation (slow breathing)
kfreq_mod   randh 20, .125
kfreq       = icps + kfreq_mod + random:i(-1/6, 1/6)

; amplitude pulse
kam         oscil3 .35, .05, gisine

; basic sound
avco			vco2 .5 + kam, kfreq
ivib_cps		init icps
until ivib_cps < 3 do
	ivib_cps /= 2
od
avco			*= .5+lfo(1/12, ivib_cps+random:i(-.125, .125))*cosseg(0, idur, 1)
avco			*= idyn
; filtering
kcf_jit		randh 9000, .15
kcf 			= cosseg(3500+icps*idyn*5, idur, icps/4)+abs(kcf_jit)*idyn
ain         diode_ladder avco, limit(kcf, 15, 13500), cosseg(1/12, idur, 1/4) * 15

arev        reverb zdf_ladder(avco, 12000, 3.5), .85
aout        sum ain, arev * .35
aout			*= 12

	$CORDELIA_OUT
	endin
