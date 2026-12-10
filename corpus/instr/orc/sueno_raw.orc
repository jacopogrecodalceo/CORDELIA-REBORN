gksueno_raw_phase init 0

	instr sueno_raw_q
gksueno_raw_q		= .905+jitter(.035, gkBEATf*3, gkBEATf/3)
	endin
	schedule("sueno_raw_q", 0, -1)

	instr sueno_raw
	$CORDELIA_QUALITIEs
	$CORDELIA_RELEASE
	$CORDELIA_ENV(
		iatk init .005
		aenv cossegr 0, iatk, 1, .005+(icps%.05), .5+(icps%.5), irel, 0
	)

a1 	vco2 idyn, icps
a2 	vco2 idyn, icps+(.005+(icps%.05))+ich

ain sum a1, a2

kharm table3 (gksueno_raw_phase+phasor:k(gkBEATf/3))%1, gisine, 1
kharm powoftwo floor(kharm*4)
kfreq = icps*floor(kharm+cossegr(-2, idur/24, 1, idur/12, 4)+idyn*8)
kfreq portk kfreq, icps%(idur/32)

icps_min init icps / 2
while icps_min > 35 do
	icps_min /= 2
od

icps_max init icps * 2
while icps_max < 13500 do
	icps_max *= 2
od


kfreq limit kfreq, icps_min, icps_max
kq		portk gksueno_raw_q, icps%(idur/4)
;alpf 	diode_ladder ain, limit(kfreq, 20, 19500), kq
ahpf, alpf, abpf, abrf svn ain, a(kfreq), a(kq), 1+idyn

idyn_in 	init 64
aout		sum ahpf*expsegr:a(1/idyn_in, idur, (1+((icps+ich)%.05))/idyn_in, irel, 1), alpf

	gksueno_raw_phase += 1/giCHs/32

	$CORDELIA_OUT
	endin
