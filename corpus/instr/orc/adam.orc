/*
	adam — triangle an octave up + FM voice, ariel basis
	each channel plays its own voice (as the old L/R pair)
	the FM index falls over the first quarter of the phrase, the vibrato
	narrows, a tremolo swells in the middle of the phrase
	tied notes: legato glissando; all of this continues through the tie
*/

	instr adam
	$CORDELIA_QUALITIEs

; once per phrase (skipped when tied)
tigoto SKIP_I
	iatk		= .015 + .04 * (1 - idyn) ^ 2 * random:i(.8, 1.2)
	irel		= .05 + .15 * idyn * random:i(.8, 1.2)
	aenv		cossegr 0, iatk, 1, irel, 0

	iphr		= max(idur, .2)		; the old curves ran over idur
	ktime		init 0
	iidx		random .5, .75
	itrem		= random:i(2.95, 9.05) / iphr
	kjit		= jitter(1, 3 / iphr, 1 / iphr)
	kresj		= jitter(.35, 3 / iphr, 1 / iphr)
	kvibo		= oscili:k(1, 3 / iphr)
	ktrem		= lfo(1, itrem)
	idyn_last	init idyn
	icps_last	init icps
SKIP_I:
	xtratim irel

	ktime		+= 1 / kr
	kph			= min(ktime / iphr, 1)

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
	a1			oscili 1, kcps * 2 + kjit * kcps / 75, gitri, iphs
	kidx		= iidx * .5 * (1 + cos($M_PI * min(ktime / (iphr / 4), 1)))
	a2			foscil 1, kcps + kvibo * kcps / (75 + 425 * kph), 1, .5, kidx, gisine, iphs

	; tremolo (the old version added the lfo to the audio as a slow offset)
	ktrenv		= min(kph * 5, 1) * min((1 - kph) * 5, 1)
	aout		= (a1 + a2) * .5 * (1 + .5 * ktrem * ktrenv)
	aout		*= adyn_line / 4

	kcut		= limit(kcps + kcps * k(adyn_line) * 9, kcps, 18000)
	aout		moogladder2 aout, kcut, .5 + kresj, itie

	aout		*= aenv * 2
	$CORDELIA_OUT

	endin
