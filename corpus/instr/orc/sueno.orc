gisueno_count init 0

	instr sueno_q
;gksueno_harm	= abs(jitter(8, gkBEATf/3, gkBEATf/12))
gksueno_phase	phasor gkBEATf/(2+abs(jitter(12, gkBEATf/3, gkBEATf/12)))
gksueno_q		= 2.5+jitter(.5, gkBEATf/3, gkBEATf/12)
	endin
	schedule("sueno_q", 0, -1)

	instr sueno
	$CORDELIA_QUALITIEs
	$CORDELIA_RELEASE
	$CORDELIA_ENV(
		iatk init .005
		aenv cossegr 0, iatk, 1, .005+(icps%.05), .5+(icps%.5), irel, 0
	)

a1 	vco2 idyn, icps
a2 	vco2 idyn, icps+(.005+(icps%.05))+ich

ain sum a1, a2

kharm = powoftwo(floor(table3:k((gksueno_phase+gisueno_count)%1, giasine, 1)*8+idyn*2))
ih i kharm
print ih
kfreq = icps*kharm
while kfreq < 20 do
	kfreq *= 2
od

while kfreq > 15500 do
	kfreq /= 2
od

kfreq portk kfreq, icps%(idur/32)

kq		portk gksueno_q, icps%(idur/4)
;alpf 	diode_ladder ain, limit(kfreq, 20, 19500), kq
ahpf, alpf, abpf, abrf svn ain/4, a(kfreq), a(kq), 1+idyn

idyn_in 	init 64
aout		sum ahpf*expsegr:a(1/idyn_in, idur, (1+((icps+ich)%.05))/idyn_in, irel, 1), alpf

	gisueno_count += 1/giCHs/12

	$CORDELIA_OUT
	endin
