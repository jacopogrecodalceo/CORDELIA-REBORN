/*
	ytie — saw through a Moog, ariel basis
	tied notes: legato glissando, the envelope does not restart
*/

	instr ytie
	$CORDELIA_QUALITIEs

; once per phrase (skipped when tied)
tigoto SKIP_I
	iatk		= .01 + .06 * (1 - idyn) ^ 2 * random:i(.8, 1.2)
	irel		= .06 + .15 * idyn * random:i(.8, 1.2)
	aenv		cossegr 0, iatk, 1, .2, .85, irel, 0
	kdrift		= cent(jspline(3, .05, .2))
	idyn_last	init idyn
	icps_last	init icps
SKIP_I:
	xtratim irel

	itie, itiestatus	tie_status
	igl		= min(.09, idur/3) ; glide time, set to idur for full-length glissandi

	if itiestatus == -1 || itiestatus == 0 then
		adyn_line	init idyn
		kcps_line	init icps
	else
		adyn_line	cosseg idyn_last, igl, idyn
		kcps_line	cosseg icps_last, igl, icps
	endif

	idyn_last	= idyn
	icps_last	= icps

	aout		vco2 1, kcps_line * kdrift, itie
	; the old fixed 3 kHz cutoff, now opening with the dynamic and the pitch
	kcut		= limit(kcps_line * 2 + 3000 * (.5 + k(adyn_line)), 50, 16000)
	aout		moogladder2 aout, kcut, .5, itie

	aout		*= aenv * adyn_line * .66
	$CORDELIA_OUT

	endin
