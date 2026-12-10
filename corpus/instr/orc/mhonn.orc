/*
	mhonn — saw + triangle fifth through a Polivoks VCF, ariel basis

	tied notes		legato glissando, envelopes not retriggered
	single notes	glide from the previous note of the same channel
						(the old mhonn behaviour), set by gkmhonn_port

	gkmhonn_port		glide amount: 0 = off, 1 = idur/8 (as before)
	gkmhonn_start	max random onset delay (s), 0 = off
	gkmhonn_shape	vco340 shape, drifts a little around this value
*/

gkmhonn_port	init 1
gkmhonn_start	init 0
gkmhonn_shape	init .5
gimhonn_last[]	init 64 ; last pitch per channel

	instr mhonn
	$CORDELIA_QUALITIEs

; once per phrase: envelopes and analog tolerances (skipped when tied)
tigoto SKIP_I
	idel		= i(gkmhonn_start) > 0 ? random:i(0, i(gkmhonn_start)) : 0
	idel		= max(min(idel, idur / 4), .001) ; a zero-length segment stalls cossegr
	iatk		= .004 + .06 * (1 - idyn) ^ 2 * random:i(.8, 1.2)
	idec		= .25 + .6 * (1 - idyn) * random:i(.8, 1.2)
	isus		= .7 + .15 * idyn
	irel		= .08 + .2 * idyn * random:i(.8, 1.2)
	idet		random -5, 5

	aenv		cossegr 0, idel, 0, iatk, 1, idec, isus, irel, 0
	kfenv		cossegr 0, idel, 0, iatk*.8, 1, idec*.7, .3, irel*.8, 0

	kdrift	= cent(jspline(3, .06, .25))
	kdrift2	= cent(jspline(4, .08, .3))

	; shape: a per-note tolerance plus a slow wander, each oscillator its own
	ishapeofs	random -.03, .03
	kshape	= limit(gkmhonn_shape + ishapeofs + jspline(.04, .05, .2), 0, 1)
	kshape2	= limit(gkmhonn_shape - ishapeofs + jspline(.04, .06, .25), 0, 1)

	idyn_last	init idyn
	icps_last	init icps

SKIP_I:
	xtratim irel

	itie, itiestatus	tie_status
	igl		= idur / 8 * i(gkmhonn_port)

	if itiestatus == -1 || itiestatus == 0 then
		; glide from the previous note of this channel, if any
		ifrom		= gimhonn_last[ich % 64]
		ifrom		= (ifrom > 0 && igl > 0) ? ifrom : icps
		adyn_line	init idyn
		kcps_line	cosseg ifrom, idel + igl, icps
	else
		; tied: glissando from the last note
		adyn_line	cosseg idyn_last, max(igl, .02), idyn
		kcps_line	cosseg icps_last, max(igl, .02), icps
	endif

	idyn_last	= idyn
	icps_last	= icps
	gimhonn_last[ich % 64] = icps

	kcps		= kcps_line * kdrift

	a1			vco340 kcps * cent(idet), kshape, 4, -1; [, idrift]
	a1/=2
	a2			vco340 kcps * kdrift2 * cent(-idet) * 3/2, kshape2, 2, -1; [, idrift]
	a2/=2

	aosc		= a1 + a2 / 2

tigoto SKIP_F
	; filter values bound to icps and idyn (once per phrase)
	icpsref	= icps							; pitch the filter values are bound to
	ipitch	= octcps(icps) - octcps(A4)		; octaves from A4
	idyncv	= idyn ^ 1.7					; soft notes stay dark
	icut	= limit(cpsoct(octcps(400) + .5 * ipitch + 3 * idyncv), 20, sr * .4)
	idrv	= 1.5 * (1 + idyncv) * 2 ^ (-.15 * ipitch)
	ihigh	= limit((octcps(icut) - octcps(2000)) / 2, 0, 1)
	ires	= limit(.6 * (1 - .3 * ihigh) * (1 + .2 * idyncv), 0, 1)
	igrit	= limit(.3 * 2 ^ (-.3 * ipitch) * (1 + .2 * idyncv), 0, 1)

	; analog tolerance: every note slightly different
	icutofs	random -.12, .12			; octaves
	iresofs	random .94, 1.06
	idrvofs	random .92, 1.08
	isettle	random -.25, .25			; attack offset, settles in ~40 ms

	; slow organic drift
	kcutj	jspline .08, .15, 1.2			; octaves
	kresj	jspline .04, .1, .8
	kdrvj	jspline .05, .1, .6
	kgritj	jspline .1, .2, 2

	ksettle	= isettle * exp(-timeinsts() / .04)
SKIP_F:

	; the cutoff follows the glissando (half keytrack, as ipitch) and the filter envelope
	kglide	= .5 * (octcps(kcps_line) - octcps(icpsref))
	kfoct	= kfenv * (1 + 2 * k(adyn_line))	; octaves of envelope opening
	kcut	= limit(cpsoct(octcps(icut) + icutofs + ksettle + kcutj + kglide + kfoct), 20, sr * .4)
	kres	= limit(ires * iresofs * (1 + kresj), 0, 1)
	kdrv	= idrv * idrvofs * (1 + kdrvj)
	kgrit	= limit(igrit * (1 + kgritj), 0, 1)
	klev	= (1 + .5 * kres) / sqrt(kdrv)

tigoto SKIP_V
	aout	polivoks_vcf aosc, kcut, kres, 0, kdrv, kgrit, klev
SKIP_V:
	aout		= aout*aenv*adyn_line*.7
	$CORDELIA_OUT

	endin
