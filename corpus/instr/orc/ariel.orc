
	instr ariel
	$CORDELIA_QUALITIEs

; these values are skipped if tied
tigoto SKIP_I
	iatk 			init idur / 3
	until iatk < 5 do
		iatk /= 2
	od
	irel				init 1
						xtratim irel

SKIP_I:

	itie, itiestatus	tie_status

	if 		itiestatus == -1 then
		;prints "SINGLE NOTE\n"

		while iatk >= idur do
			iatk /= 2
		od

		isus				random .75, 1

		adyn_line		init idyn
		aenv				cossegr 0, iatk, 1, idur - iatk, isus, irel, 0
		kcps_line		init icps

	elseif itiestatus == 0 then
		;prints "TIED: INITIAL NOTE\n"

		aenv				cosseg 0, iatk, 1
		adyn_line		init idyn
		kcps_line		init icps

		idyn_last		init idyn
		icps_last		init icps

	elseif itiestatus == 1 then
		;prints "TIED: MIDDLE NOTE\n"

		aenv				init 1
		adyn_line		cosseg idyn_last, idur, idyn
		kcps_line		cosseg icps_last, idur, icps

		idyn_last		init idyn
		icps_last		init icps

	elseif itiestatus == 2 then
		;prints "TIED: END NOTE\n"
		irel init idur/2
			xtratim irel
		aenv        	cossegr	1, idur, isus, irel, 0
		adyn_line		cosseg idyn_last, idur, idyn
		kcps_line		cosseg icps_last, idur, icps

	endif

tigoto SKIP_K
	; if it is TIED note skip this
	kjitter_cps = jitter(3500, 1, 1/32)
	kjitter_q   = 5.25+jitter(4.5, 1/12, 1/32)

SKIP_K:

	avco		vco2 1, kcps_line, itie
	;aout		diode_ladder avco, 7500+kjitter_cps+k(adyn_line)*11500, kjitter_q, 1, 1.15, itie
	aout		K35_lpf avco, 7500+kjitter_cps+k(adyn_line)*11500, kjitter_q, 1, .95, itie

	aout		= aout*aenv*adyn_line
	$CORDELIA_OUT

	endin



