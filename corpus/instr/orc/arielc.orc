	instr arielc
	$CORDELIA_QUALITIEs

; once per phrase: envelopes and analog tolerances (skipped when tied)
tigoto SKIP_I
	iatk		= .003 + .045 * (1 - idyn) ^ 2 * random:i(.8, 1.2)
	idec		= .18 + .5 * (1 - idyn) * random:i(.8, 1.2)
	isus		= .65 + .15 * idyn
	irel		= .06 + .14 * idyn * random:i(.8, 1.2)
	idet		random -7, 7

	aenv		cossegr 0, iatk, 1, idec, isus, irel, 0
	kfenv		cossegr 0, iatk*.7, 1, idec*.6, .25, irel*.8, 0

	kdrift	= cent(jspline(3, .07, .3))
	kdrift2	= cent(jspline(3, .09, .35))
	kq			= 2.75 + jspline(.5, .05, .2)

	idyn_last	init idyn
	icps_last	init icps

SKIP_I:
	xtratim irel

	itie, itiestatus	tie_status
	igl		= (itiestatus == 1 ? idur : min(.09, idur/3)) ; glide time: a glissando lasts as long as it's written

	if itiestatus == -1 || itiestatus == 0 then
		adyn_line	init idyn
		kcps_line	init icps
	else
		adyn_line	cosseg idyn_last, igl, idyn
		kcps_line	cosseg icps_last, igl, icps
	endif

	idyn_last	= idyn
	icps_last	= icps

	kcps		= kcps_line * kdrift
	avco		vco2 .5, kcps * cent(idet), itie
	avco		+= vco2(.5, kcps * kdrift2 * cent(-idet), itie)
	avco		+= vco2(.2, kcps / 2, 10 + itie)

	kcut		= limit(300 + kcps_line * (1.5 + kfenv * (4 + 20 * k(adyn_line))), 20, 18000)
	aout		K35_lpf avco, kcut, kq, 1, .95, itie

	aout		= aout*aenv*adyn_line*.8
	$CORDELIA_OUT

	endin