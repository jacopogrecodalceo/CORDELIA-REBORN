	instr cascadexp
Sinstr	init "cascadexp_instr"
	$CORDELIA_QUALITIEs
iarp		init .0125

	schedule Sinstr, 0,	idur, idyn, ienv, icps, ich, Sinstr_out
	schedule Sinstr, random:i(0, iarp),	idur, idyn, ienv, icps, ich, Sinstr_out
	schedule Sinstr, random:i(0, iarp),	idur, idyn, ienv, icps, ich, Sinstr_out
	turnoff
	endin
	

	instr cascadexp_instr
	$CORDELIA_QUALITIEs
	$CORDELIA_RELEASE
	$CORDELIA_ENV(
		aenv cossegr 0, .005, 1, idur/2, .5, (idur/2)-.005, .35, irel, 0
	)

ipan	init icps/95

idyn	init idyn

;			1st harmonic
asquare 		oscil3	1, expseg(icps, idur, icps+random:i(-ipan, ipan)), gisquare
asaw			oscil3	idyn, icps*asquare, gisine

;			2nd harmonic
aharm_mod		oscil3	1, expseg(icps, idur, icps+random:i(-ipan, ipan)*4), gitri
aharm2_out		oscil3	idyn/32, icps*aharm_mod*7, gisquare

;			3rd harmonic
i1multi3		init 2
a2multi3		cosseg 24, idur, 12
kharm3amp		expseg 12, idur, 32

aharm3_mod		oscil3	1, expseg(icps, idur, icps+random:i(-ipan, ipan)*i1multi3), gisquare
aharm3_out		oscil3	idyn/kharm3amp, icps*aharm_mod*a2multi3, gisquare

;			total
asyn			=	asaw + aharm2_out + aharm3_out

adel			expseg random:i(.0015, .0075), idur, random:i(.075, .0075)

kfb				expseg random:i(.75, .705), idur, random:i(.15, .25)

aout			flanger asyn, adel, kfb	

aout			buthp aout, icps - icps/12

	$CORDELIA_OUT
	endin


	
