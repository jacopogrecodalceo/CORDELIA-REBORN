	instr cascade
	$CORDELIA_QUALITIEs
	$CORDELIA_RELEASE
	$CORDELIA_ENV(
		aenv cossegr 0, .005, 1, idur/2, .5, (idur/2)-.005, .35, irel, 0
	)
idur	init idur*3

ipan	init icps/100

asquare 		poscil	1, expseg(icps, idur, icps+random:i(-ipan, ipan)), gisquare
asaw			poscil	$dyn_var, icps*asquare, gisaw

adel			linseg idur/48, idur, idur*random:i(3.95, 4)

kfb			expseg random:i(.015, .075), idur, random:i(.5, .75)

aout			flanger asaw, adel, kfb
aout			/= 16

	$CORDELIA_OUT
	endin
