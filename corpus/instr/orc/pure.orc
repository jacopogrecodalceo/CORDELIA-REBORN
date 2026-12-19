/*
	pure — triangle with a wide, slow wobble through a Moog, ariel basis
	each channel plays its own voice (as the old L/R pair)
	tied notes: legato glissando, the wobble continues
*/

	instr pure
	$CORDELIA_QUALITIEs

; once per phrase (skipped when tied)
tigoto SKIP_I
	iatk		= .015 + .05 * (1 - idyn) ^ 2 * random:i(.8, 1.2)
	irel		= .05 + .15 * idyn * random:i(.8, 1.2)
	aenv		cossegr 0, iatk, 1, irel, 0
	iphr		= max(idur, .2)
	kjit		= jitter(1, 3 / iphr, 1 / iphr)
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

	kcps		= kcps_line
	until kcps < 15000 do
		kcps /= 2
	od

	iphs		= itie == 1 ? -1 : 0
	aout		oscili 1, kcps + kjit * kcps / 50, gitri, iphs
	aout		moogladder2 aout, limit(kcps + kcps * k(adyn_line) * 5, 20, 18000), .5, itie

	aout		*= aenv * adyn_line
	$CORDELIA_OUT

	endin
