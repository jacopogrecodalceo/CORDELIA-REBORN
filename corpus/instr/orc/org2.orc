giorg2_vib_vals[] fillarray 6, 3, 4, 1, 1.5

	instr org2
	$CORDELIA_QUALITIEs
	$CORDELIA_RELEASE
	$CORDELIA_ENV(
		aenv cossegr 0, .005, 1, idur/2, .5, (idur/2)-.005, .15, irel, 0
	)

ilen		int random:i(4, 8)
ival[]	init ilen
indx init 0
while indx < ilen do
	ival[indx] = giorg2_vib_vals[random:i(0, lenarray(giorg2_vib_vals))]
	indx += 1
od

kc1			cosseg 5, idur, 7.5
kc2			= 5-jitter(3.5, .125/idur, 1/idur) 

kvib_depth	cosseg 0, idur, random(.075, 1/8)
kvib_rate	= gkBEATf*ival[cosseg(0, idur, ilen-1)]

aout		fmb3 idyn, icps, kc1, kc2, kvib_depth, kvib_rate
aout		/= 2
	$CORDELIA_OUT
	endin
