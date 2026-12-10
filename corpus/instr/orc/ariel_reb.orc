	instr ariel_reb
	$CORDELIA_QUALITIEs

	itie, itiestatus	tie_status			; -1 alone, 0 first, 1 middle, 2 last

	; once per gesture (a note alone, or the first of a tie): kept through the tie
	if itiestatus <= 0 then
		isus		random .75, 1
		irel		init .5
		if itiestatus == -1 then
			iatk	limit idur/3, .005, .35
		else
			iatk	init .01 + (1 - idyn) * .075	; the length isn't known yet: soft = slower
		endif
		idyn_last	init idyn
		icps_last	init icps
	endif
		xtratim irel

	; ONE envelope for the whole gesture: not re-initialised on tied notes, so it goes on
	tigoto SKIP_ENV
	if itiestatus == -1 then
		aenv	cossegr 0, iatk, 1, idur - iatk, isus, irel, 0
	else
		aenv	cossegr 0, iatk, 1, irel, 0	; up, held until the gesture really ends, released
	endif
SKIP_ENV:

	; pitch and level: each piece moves from where the previous one arrived
	if itiestatus <= 0 then
		kcps	init icps
		adyn	init idyn
		kjitter_cps = jitter(3500, 1, 1/32)
		kjitter_q   = 9.25+jitter(4.5, 1/12, 1/32)
	else
		kcps	cosseg icps_last, idur, icps
		adyn	cosseg idyn_last, idur, idyn
	endif
	idyn_last	init idyn
	icps_last	init icps


	avco		vco2 1, kcps, itie
	aout		diode_ladder avco, 7500+kjitter_cps+k(adyn)*11500, kjitter_q, 1, 1.15, itie
	aout		*= aenv*adyn
	$CORDELIA_OUT
	endin



