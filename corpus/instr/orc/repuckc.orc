/*
	repuck — repluck string driven by a slow square, with a resonant noise
	comb, ariel basis
	no glissando: repluck's pitch is fixed for each pluck, so a tied note
	re-plucks legato at the new pitch (the envelope does not restart)
*/

instr repuckc
	$CORDELIA_QUALITIEs

	itie, itiestatus	tie_status
	icpsf		= icps
	until icpsf < 15000 do
		icpsf /= 2
	od

; once per phrase (skipped when tied)
tigoto SKIP_I
	irel		= .08 + .25 * idyn * random:i(.8, 1.2)
	aenv		cossegr 0, .005, 1, irel, 0
	kresj		= jitter(.25, 3 / max(idur, .2), 1 / max(idur, .2))
SKIP_I:
	xtratim irel

	idet		random -.25, .25
	arep		repluck random:i(.015, .35), 1, icpsf + idet, randomh:k(.25, .95, random:i(.05, .15)), random:i(.05, .65), poscil(1, random:i(.05, .25), gisquare)

	anoi		fractalnoise 1/2, expseg(.95, idur, .05)
	krvt		cosseg idur, idur, idur / random:i(2, 12)
	acom		comb anoi + arep, krvt, 1 / icpsf
	acom		balance2 acom, arep

	aout		buthp arep + acom, 20
	aout		buthp aout / 2, icpsf - icpsf / 12
	amoog		moogladder2 aout, limit(icpsf * (2 + 2 * idyn), icpsf, 15000), .5 + kresj
	amoog		balance2 amoog, aout

	aout		= amoog * aenv * idyn / 6
	$CORDELIA_OUT

	endin
