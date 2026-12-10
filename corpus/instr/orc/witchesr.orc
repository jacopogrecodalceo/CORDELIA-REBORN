; 361007
; witches reborn, with noise and more control

gkwitchesr_mod		init 1 ;mod parameter for witchesr instr
gkwitchesr_idx		init 3 ;index parameter for witchesr instr
gkwitchesr_detune	init 0 ;detune parameter for witchesr instr

	instr witchesr
Sinstr	init "witchesr_instr"
	$CORDELIA_QUALITIEs

idx		init i(gkwitchesr_idx)
idetune 	init i(gkwitchesr_detune)

	schedule Sinstr, 0, 													idur, idyn,			ienv,				icps,							ich, Sinstr_out, idx
	schedule Sinstr, random:i(idur/16, (idur/16)*2),			idur, idyn/3,		ienv,				(icps*2)+idetune, 		ich, Sinstr_out, idx
	schedule Sinstr, random:i(idur/12, (idur/12)*2),			idur, idyn/5,		ienv, 			(icps*3)+(idetune*2), 	ich, Sinstr_out, idx

	schedule Sinstr, random:i(idur/5, (idur/5)*2),				idur, idyn/12,		ienv, 			(icps*7)+(idetune*2), 	ich, Sinstr_out, idx
	schedule Sinstr, random:i(idur/3, (idur/3)*2),				idur, idyn/16,		ienv, 			(icps*11)+(idetune*3),	ich, Sinstr_out, idx

	turnoff
	endin


	instr witchesr_instr
	$CORDELIA_QUALITIEs
	$CORDELIA_RELEASE
	$CORDELIA_ENV(
		aenv cossegr 0, .05, 1, idur/2, .5, (idur/2)-.05, .35, irel, 0
	)
	idx init p9

kcar 	= int(cosseg:k(limit(idur, 1, 7), idur, 1))+jitter(.05, 1/4, 1/24)
amod 	a gkwitchesr_mod
kndx	= expseg:k(1.05, idur, 1+idx)-1

/* -------------------------------------------------------------------------- */
/*                                    noise                                   */
/* -------------------------------------------------------------------------- */
kdust_density	cosseg 9, idur, 3
adust				dust 1/2, kdust_density+jitter(1, 1/2, 1/12)
afract 			fractalnoise 1/12, 1+jitter(1, 1, 1/12)
anoi				sum adust, afract

aosc				foscili idyn, icps+jitter(.05, 1/idur, 2), kcar, amod+jitter(.0015, 1/idur, 2), kndx+jitter(.05, 1/idur, 2), gitri

ifft_size init 1024
ioverlap init ifft_size/4
iwin_size init ifft_size
iwin_shape init 1
fftin     pvsanal aosc, ifft_size, ioverlap, iwin_size, iwin_shape	;fft-analysis of the audio-signal
aout      pvsynth fftin					;resynthesis

;aout				sum aosc, across/3*cossegr(0, idur, 1, irel, 2)
aout				/= 2

	$CORDELIA_OUT
	endin
