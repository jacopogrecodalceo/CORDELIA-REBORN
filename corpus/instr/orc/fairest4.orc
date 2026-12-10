/*
	fairest4 — sine, ariel basis
	(the old version called vco2 with gisine as its mode,
	so it played a vco2 waveform, not a sine)
*/

	instr fairest4
	$CORDELIA_QUALITIEs

tigoto SKIP_I
	iatk		= .01 + .08 * (1 - idyn) ^ 2 * random:i(.8, 1.2)
	irel		= .1 + .25 * idyn * random:i(.8, 1.2)
	aenv		cossegr 0, iatk, 1, irel, 0
	kdrift		= cent(jspline(2, .05, .2))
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

	iphs		= itie == 1 ? -1 : 0
	aout		oscili 1, kcps_line * kdrift, gisine, iphs
	aout		*= aenv * adyn_line
	$CORDELIA_OUT

	endin
