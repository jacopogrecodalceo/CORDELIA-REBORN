/*
	burd — two breathing, detuned saws, ariel basis

	each channel plays its own harmonic (as before): even channels the
	fundamental, odd channels the octave
	the two saws swell slowly (|sin| at ~.13 and ~.27 Hz), detuned by up
	to ±17 cents, and drift a little; the Moog only colours (level kept)

	tied notes: legato glissando; swells, detuning and filter continue
*/

	instr burd
	$CORDELIA_QUALITIEs

	iharm		= (ich % 2) + 1

; once per phrase: envelope, tolerances, swell phases (skipped when tied)
tigoto SKIP_I
	iatk		= .01 + .12 * (1 - idyn) ^ 2 * random:i(.8, 1.2)
	irel		= .15 + .35 * idyn * random:i(.8, 1.2)
	aenv		cossegr 0, iatk, 1, irel, 0

	; detuning as before (±1% = ±17 cents), as ratios so it follows the glissando
	idet1		= 1 + random:i(-.01, .01)
	idet2		= 1 + random:i(-.01, .01)
	kdrift1		= cent(jspline(3, .05, .2))
	kdrift2		= cent(jspline(3, .06, .25))

	; swells: same rates as before, but starting part-way up so that short
	; notes are not silent, and never fully closing
	irate1		= (iharm * 8) / random:i(55, 65)
	irate2		= ((iharm + 1) * 8) / random:i(55, 65)
	iph1		random .15, .35
	iph2		random .15, .35
	ktime		init 0

	kresj		= jitter(.15, 1/max(idur, .1), 3/max(idur, .1))

	idyn_last	init idyn
	icps_last	init icps
SKIP_I:
	xtratim irel

	ktime		+= 1 / kr
	kswell1		= .15 + .85 * abs(sin($M_PI * (irate1 * 2 * ktime + iph1)))
	kswell2		= .15 + .85 * abs(sin($M_PI * (irate2 * 2 * ktime + iph2)))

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

	kcps		= kcps_line * iharm
	a1			vco2 kswell1, kcps * idet1 * kdrift1, itie
	a2			vco2 kswell2 * .75, kcps * idet2 * kdrift2, itie
	apre		= a1 + a2

	; brightness from the dynamic, as before (20k * dyn * 2.75), kept below nyquist
	kdyn		= k(adyn_line)
	kcut		= limit(20000 * kdyn * 2.75, 150, sr * .4)
	aout		moogladder2 apre, kcut, .25 + kresj, itie

	aout		*= aenv * adyn_line * .5	; two saws peak at 1.75: keep headroom
	$CORDELIA_OUT

	endin
