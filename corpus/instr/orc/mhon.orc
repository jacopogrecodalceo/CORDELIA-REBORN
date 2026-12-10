/*
	mhon — saw + triangle fifth through a Moog ladder, ariel basis

	tied notes		legato glissando, envelopes not retriggered
	single notes	glide from the previous note of the same channel
						(the old mhon behaviour), set by gkmhon_port

	gkmhon_port		glide amount: 0 = off, 1 = idur/8 (as before)
	gkmhon_start	max random onset delay (s), 0 = off
*/

gkmhon_port		init 1
gkmhon_start	init 0
gimhon_last[]	init 64 ; last pitch per channel

	instr mhon
	$CORDELIA_QUALITIEs

; once per phrase: envelopes and analog tolerances (skipped when tied)
tigoto SKIP_I
	idel		= i(gkmhon_start) > 0 ? random:i(0, i(gkmhon_start)) : 0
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
	kqdrift	= jspline(.04, .05, .2)

	idyn_last	init idyn
	icps_last	init icps

SKIP_I:
	xtratim irel

	itie, itiestatus	tie_status
	igl		= idur / 8 * i(gkmhon_port)

	if itiestatus == -1 || itiestatus == 0 then
		; glide from the previous note of this channel, if any
		ifrom		= gimhon_last[ich % 64]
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
	gimhon_last[ich % 64] = icps

	iphs		= itie == 1 ? -1 : 0
	kcps		= kcps_line * kdrift
	a1			oscil3 1/2, kcps * cent(idet), gisaw, iphs
	a2			oscil3 1/2, kcps * kdrift2 * cent(-idet) * 3/2, gitri, iphs
	aosc		= a1 + a2 / 4

	kdyn		= k(adyn_line)
	kcut		= limit(120 + kcps_line * (2 + kfenv * (6 + 18 * kdyn)), 25, 18000)
	kq			= limit(.15 + .55 * kdyn + kqdrift, 0, .95)
	aout		moogladder2 aosc, kcut, kq, itie

	aout		= aout*aenv*adyn_line*.7
	$CORDELIA_OUT

	endin
