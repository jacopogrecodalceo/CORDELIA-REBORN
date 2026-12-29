/*
	yin — two detuned saws through a 2-pole ZDF lowpass, ariel basis
	the filter follows the pitch (half keytracking, now also through the
	glissando) and opens 1-2 octaves with its own envelope
	tied notes: legato glissando, the envelopes do not restart
*/

	instr yin
	$CORDELIA_QUALITIEs

; once per phrase (skipped when tied)
tigoto SKIP_I
	iatk		= .01 + .05 * (1 - idyn) ^ 2 * random:i(.8, 1.2)
	irel		= .06 + .15 * idyn * random:i(.8, 1.2)
	$CORDELIA_ENV(
		aenv		cossegr 0, iatk, 1, irel, 0
	)	
	; filter envelope: opens fast, settles to a third, closes with the note
	kfenv		cossegr 0, iatk, 1, .3 + .5 * (1 - idyn), .35, irel, 0
	idet		random .023, .05		; semitones
	ifenv		random 1, 2				; octaves of filter opening
	kdrift		= cent(jspline(2, .05, .2))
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

	kc			= kcps_line * kdrift
	asig		vco2 1, kc, itie
	asig		+= vco2(1, kc * semitone(idet), itie)
	asig		*= 1/2

	kcut		= limit(cpsoct(kfenv * ifenv + 4 + octcps(kcps_line) * .5), 20, 17500)
	asig		zdf_2pole asig, kcut, 1, 0, itie

	aout		= asig * aenv * adyn_line * 1.25
	$CORDELIA_OUT

	endin
