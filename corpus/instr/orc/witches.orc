gkwitches_mod		init 1 ;mod parameter for witches instr
gkwitches_idx		init 3 ;index parameter for witches instr
gkwitches_detune	init 0 ;detune parameter for witches instr

	instr witches
Sinstr	init "witches_instr"
	$CORDELIA_QUALITIEs

idx		init i(gkwitches_idx)
idetune 	init i(gkwitches_detune)

	schedule Sinstr, 0, 											idur, idyn, 				ienv,		icps,							ich, Sinstr_out, idx
	schedule Sinstr, random:i(idur/16, (idur/16)*2),			idur, idyn/3,		ienv,		(icps*2)+idetune, 		ich, Sinstr_out, idx
	schedule Sinstr, random:i(idur/12, (idur/12)*2),			idur, idyn/5,		ienv, 	(icps*3)+(idetune*2), 	ich, Sinstr_out, idx

	schedule Sinstr, random:i(idur/5, (idur/5)*2),			idur, idyn/12,	ienv, 			(icps*7)+(idetune*2), 	ich, Sinstr_out, idx
	schedule Sinstr, random:i(idur/3, (idur/3)*2),			idur, idyn/16,	ienv, 			(icps*11)+(idetune*3),	ich, Sinstr_out, idx

	turnoff
	endin

	

	instr witches_instr
	$CORDELIA_QUALITIEs
	$CORDELIA_RELEASE
	$CORDELIA_ENV(
		aenv cossegr 0, .005, 1, idur/2, .5, (idur/2)-.005, .35, irel, 0
	)
	idx init p9

kcar 	= int(expseg:k(1, idur, limit(idur, 1, 7)))
amod 	a gkwitches_mod
kndx	= expseg:k(1.05, idur, 1+idx)-1

aout	foscili idyn, icps+jitter(.05, 1/idur, 2), kcar, amod+jitter(.0015, 1/idur, 2), kndx+jitter(.05, 1/idur, 2), gisine
aout /= 2
	$CORDELIA_OUT
	endin
