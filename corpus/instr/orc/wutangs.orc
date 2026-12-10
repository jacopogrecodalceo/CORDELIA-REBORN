	instr wutangs
	$CORDELIA_QUALITIEs

itie, itie_status	tie_status			; -1 alone, 0 first, 1 middle, 2 last

; once per gesture (a note alone, or the first of a tie): kept through the tie
if itie_status <= 0 then
	isus		random .75, 1
	irel		init 1/2
	if itie_status == -1 then
		iatk	limit idur/3, .05, .35
	else
		iatk	init .015 + (1 - idyn) * .75	; the length isn't known yet: soft = slower
	endif
	iharm_fact	init 3
	idyn_last	init idyn
	icps_last	init icps

endif
	xtratim irel

; ONE envelope for the whole gesture: init skipped on tied notes, perf goes on
tigoto SKIP_ENV
	if itie_status == -1 then
		; SINGLE NOTE
		aenv	cossegr 0, iatk, 1, idur - iatk, isus, irel, 0
	else
		; up, held until the gesture really ends, released
		aenv	cossegr 0, iatk, 1, irel, 0
	endif
SKIP_ENV:

	; pitch and level: re-initialised on every tie, each piece glides from where the previous arrived
	if itie_status <= 0 then
		kcps		init icps
		adyn		init idyn
	else
		kcps		cosseg icps_last, idur, icps
		adyn		cosseg idyn_last, idur, idyn
	endif
	idyn_last	init idyn
	icps_last	init icps

; MODULATIONS: init skipped on tied notes (state kept), but they keep running
tigoto SKIP_OSC
	kvib_amp		= kcps*cent(15)-kcps
	kvib_freq	= .5+jitter(1/8, 1/8, 1/32)
	kcps_var		= vibr(kvib_amp, kvib_freq, gisine)

	kcx1			= k(adyn)*2
	kcx2			= k(adyn)*(2+jitter(1, 1/12, 1/24))
	krx1			= k(adyn)*(2+jitter(1, 1/12, 1/24))
	krx2			= k(adyn)*(2+jitter(1, 1/12, 1/24))
	

	ain			wterrain 1/2, kcps+kcps_var*k(aenv), kcx1, kcx2, krx1, krx2, gitri, gisine
	; HARMs
	ah1			wterrain 1/(4+jitter(2, 1/4, 1/8)), kcps*3, kcx1/iharm_fact, kcx2/iharm_fact, krx1/iharm_fact, krx2/iharm_fact, gisaw, gisquare
	ah2			wterrain 1/(4+jitter(2, 1/4, 1/8)), kcps*4, kcx1/iharm_fact, kcx2/iharm_fact, krx1/iharm_fact, krx2/iharm_fact, gisaw, gitri

SKIP_OSC:

	aharms		sum ah1, ah2

	; FILTRE
	aharms		moogladder2 aharms, 7500+(11500*k(adyn)), limit(kcx1, 0, .95), itie

	aout			sum ain, aharms

	aout			*= adyn
	aout			*= aenv

	$CORDELIA_OUT
	endin