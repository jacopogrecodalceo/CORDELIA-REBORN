; 361007
; witches reborn, with noise and more control

gkwitchesx_mod		init 1 ;mod parameter for witchesx instr
gkwitchesx_idx		init 3 ;index parameter for witchesx instr
gkwitchesx_detune	init 0 ;detune parameter for witchesx instr

	instr witchesx
Sinstr	init "witchesx_instr"
	$CORDELIA_QUALITIEs

idx		init i(gkwitchesx_idx)
idetune 	init i(gkwitchesx_detune)

	schedule Sinstr, 0, 													idur, idyn,			ienv,				icps,							ich, Sinstr_out, idx
	schedule Sinstr, random:i(idur/16, (idur/16)*2),			idur, idyn/3,		ienv,				(icps*2)+idetune, 		ich, Sinstr_out, idx
	schedule Sinstr, random:i(idur/12, (idur/12)*2),			idur, idyn/5,		ienv, 			(icps*3)+(idetune*2), 	ich, Sinstr_out, idx

	schedule Sinstr, random:i(idur/5, (idur/5)*2),				idur, idyn/12,		ienv, 			(icps*7)+(idetune*2), 	ich, Sinstr_out, idx
	schedule Sinstr, random:i(idur/3, (idur/3)*2),				idur, idyn/16,		ienv, 			(icps*11)+(idetune*3),	ich, Sinstr_out, idx

	turnoff
	endin


	instr witchesx_instr
	$CORDELIA_QUALITIEs
	$CORDELIA_RELEASE
	$CORDELIA_ENV(
		aenv cossegr 0, .05, 1, idur/2, .5, (idur/2)-.05, .35, irel, 0
	)
	idx init p9

kcar 	= int(expseg:k(1, idur, limit(idur, 1, 7)))+jitter(.05, 1/4, 1/24)
amod 	a gkwitchesx_mod
kndx	= expseg:k(1.05, idur, 1+idx)-1

/* -------------------------------------------------------------------------- */
/*                                    noise                                   */
/* -------------------------------------------------------------------------- */
kdust_density	cosseg 9, idur, 3
adust				dust 1/2, kdust_density+jitter(1, 1/2, 1/12)
afract 			fractalnoise 1/12, 1+jitter(1, 1, 1/12)
anoi				sum adust, afract

aosc				foscili idyn, icps+jitter(.05, 1/idur, 2), kcar, amod+jitter(.0015, 1/idur, 2), kndx+jitter(.05, 1/idur, 2), gisine
across      	cross2 aosc, anoi, 4096, 2, gihanning, 1
aout				sum aosc, across/3*cossegr(0, idur, 1, irel, 2)
aout				/= 2

	$CORDELIA_OUT
	endin
