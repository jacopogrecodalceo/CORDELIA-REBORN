/*
	xylo — mallet: six partials between xylophone and vibraphone, ariel basis
	short notes sound like a xylophone, notes of 2 s or more like a vibraphone
	(as the old ftmorf on the duration, now computed per note: the old
	shared table was overwritten by every other note playing at once)
	each partial decays on its own, the higher ones faster
	louder = harder mallet: stronger upper partials, brighter filter
	vibraphone side: a gentle motor tremolo
	tied notes: the partials glide (no new strike)
*/

gixylo_ft		ftgen 0, 0, 8, -2, 1, 3.932, 9.538, 16.688, 24.566, 31.147
gixylo_vibes	ftgen 0, 0, 8, -2, 1, 3.997, 9.469, 15.566, 20.863, 29.440

	instr xylo
	$CORDELIA_QUALITIEs

	icpsf		= icps
	until icpsf < 15000 do
		icpsf /= 2
	od

; once per phrase (skipped when tied)
tigoto SKIP_I
	imix		= limit(idur / 2, 0, 1)
	ir1			= tab_i(0, gixylo_ft) + (tab_i(0, gixylo_vibes) - tab_i(0, gixylo_ft)) * imix
	ir2			= tab_i(1, gixylo_ft) + (tab_i(1, gixylo_vibes) - tab_i(1, gixylo_ft)) * imix
	ir3			= tab_i(2, gixylo_ft) + (tab_i(2, gixylo_vibes) - tab_i(2, gixylo_ft)) * imix
	ir4			= tab_i(3, gixylo_ft) + (tab_i(3, gixylo_vibes) - tab_i(3, gixylo_ft)) * imix
	ir5			= tab_i(4, gixylo_ft) + (tab_i(4, gixylo_vibes) - tab_i(4, gixylo_ft)) * imix
	ir6			= tab_i(5, gixylo_ft) + (tab_i(5, gixylo_vibes) - tab_i(5, gixylo_ft)) * imix

	; decays: a short xylophone, a long vibraphone, lower notes longer
	it0			= (.5 + 3.5 * imix) * (440 / icpsf) ^ .3 * random:i(.92, 1.08)
	; mallet: louder = harder = stronger upper partials; above 18 kHz: silent
	ih			= 1.3 - .9 * idyn
	ig1			= 1
	ig2			= ir2 ^ -ih * (icpsf * ir2 < 18000 ? 1 : 0)
	ig3			= ir3 ^ -ih * (icpsf * ir3 < 18000 ? 1 : 0)
	ig4			= ir4 ^ -ih * (icpsf * ir4 < 18000 ? 1 : 0)
	ig5			= ir5 ^ -ih * (icpsf * ir5 < 18000 ? 1 : 0)
	ig6			= ir6 ^ -ih * (icpsf * ir6 < 18000 ? 1 : 0)
	ae1			expseg 1, it0, .001
	ae2			expseg 1, it0 / ir2 ^ .7, .001
	ae3			expseg 1, it0 / ir3 ^ .7, .001
	ae4			expseg 1, it0 / ir4 ^ .7, .001
	ae5			expseg 1, it0 / ir5 ^ .7, .001
	ae6			expseg 1, it0 / ir6 ^ .7, .001

	irel		= .08 + .1 * idyn
	aenv		cossegr 0, .002, 1, irel, 0
	kmotor		= 1 - .25 * imix * .5 * (1 + lfo(1, 5.2))
	kresj		= jitter(.2, 5 / max(idur, .2), 1 / max(idur, .2))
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

	kc			= kcps_line * (icpsf / icps)
	iphs		= itie == 1 ? -1 : 0
	a1			oscil3 ig1, kc * ir1, gisine, iphs
	a2			oscil3 ig2, kc * ir2, gisine, iphs
	a3			oscil3 ig3, kc * ir3, gisine, iphs
	a4			oscil3 ig4, kc * ir4, gisine, iphs
	a5			oscil3 ig5, kc * ir5, gisine, iphs
	a6			oscil3 ig6, kc * ir6, gisine, iphs
	aout		= (a1 * ae1 + a2 * ae2 + a3 * ae3 + a4 * ae4 + a5 * ae5 + a6 * ae6) * kmotor

	kcut		= limit(kc * (1.5 + 6 * k(adyn_line)), 50, 18000)
	aout		moogladder2 aout, kcut, .5 + kresj, itie

	aout		*= aenv * adyn_line * .5
	$CORDELIA_OUT

	endin
