/*
	fairest2 — ariel basis
	tied notes: legato glissando; envelopes, filter sweep, distortion and
	tremolo continue through the tie instead of restarting.
	The timbre curves (distortion, filter, tremolo) run over the first note
	of the phrase, as they ran over idur before.
*/

	instr fairest2
	$CORDELIA_QUALITIEs

; once per phrase: envelope, tolerances, timbre curves (skipped when tied)
tigoto SKIP_I
	iatk		= .004 + .05 * (1 - idyn) ^ 2 * random:i(.8, 1.2)
	irel		= .08 + .2 * idyn * random:i(.8, 1.2)
	aenv		cossegr 0, iatk, 1, irel, 0

	iphr		= idur			; time scale of the timbre curves
	ktime		init 0
	idist0		random .15, .85
	imoogr		random .65, .895
	imoogofs	random -15, 15
	idet1		random -1, 1		; Hz, as before
	idet2		random -1, 1
	idet3		random -1, 1
	idet4		random -1, 1
	kdrift		= cent(jspline(2, .05, .2))

	idyn_last	init idyn
	icps_last	init icps

SKIP_I:
	xtratim irel

	ktime		+= 1 / kr
	kph		= min(ktime / iphr, 1)

	itie, itiestatus	tie_status
	igl		= min(.09, idur/3) ; glide time, set to idur for full-length glissandi

	if itiestatus == -1 || itiestatus == 0 then
		adyn_line	init idyn
		kcps_line	cosseg icps/2, idur/50, icps ; the attack scoop from the octave below
	else
		adyn_line	cosseg idyn_last, igl, idyn
		kcps_line	cosseg icps_last, igl, icps
	endif

	idyn_last	= idyn
	icps_last	= icps

tigoto SKIP_K
	; tremolo, growing over the phrase
	kvibfreq	= randomi:k(1.5, 5, .25, 3)
	ivibofs		random -.15, .15
	atrem		lfo .25, kvibfreq + ivibofs
SKIP_K:

	iphs		= itie == 1 ? -1 : 0
	kcps		= kcps_line * kdrift
	atri1		oscil3 1, kcps + idet1, gitri, iphs
	asin1		oscil3 1/4, kcps*3 + idet2, gisine, iphs
	asqu1		oscil3 1/12, kcps/2 + idet3, gisquare, iphs
	aharm1		oscil3 1/8, kcps*6/2 + idet4, gisquare, iphs

	aout		= (atri1 + asin1 + asqu1 + aharm1) / 4

	; distortion fades from idist0 to .05 over the phrase
	kdist		= idist0 * (.05 / idist0) ^ kph
	aout		distort aout, kdist, gitri, 10, itie

	icps_moog	= icps*8
	until icps_moog < 15000 do
		icps_moog /= 2
	od
	; the filter falls from the moog peak to the fundamental, following the glissando
	kcut		= kcps_line + (icps_moog + imoogofs) * (.05 / (icps_moog + imoogofs)) ^ kph
	if kph < .9 then
		kres	= .5 * (imoogr / .5) ^ (kph / .9)
	else
		kres	= imoogr * (.25 / imoogr) ^ ((kph - .9) / .1)
	endif
	aout		moogladder aout, limit(kcut, 20, 18000), kres, itie
	aout		K35_hpf aout, 25, 7.5, 0, 1, itie

	; tremolo depth idyn/4, growing from nothing over the phrase
	ktremenv	= .0005 ^ (1 - kph)
	aout		*= adyn_line * .75 + atrem * adyn_line * ktremenv
	aout		*= aenv
	$CORDELIA_OUT

	endin
