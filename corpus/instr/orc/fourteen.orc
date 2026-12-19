/*
	fourteen — the old instr 14: a triangle that swells, ariel basis
	single note: attack, then it fades across the note
	tied notes: legato glissando, each tied note swells (.5 -> 1 -> .5)
	and the last one fades out, as in the original
*/

	instr fourteen
	$CORDELIA_QUALITIEs

; once per phrase (skipped when tied)
tigoto SKIP_I
	kdrift		= cent(jspline(2, .05, .2))
	idyn_last	init idyn
	icps_last	init icps
SKIP_I:

	itie, itiestatus	tie_status
	iatk		= min(.05, idur / 4)
	idec		= min(.05, idur / 4)

	if itiestatus == -1 then
		aenv		cosseg 0, iatk, 1, idec, .5, idur - iatk - idec, 0
		adyn_line	init idyn
		kcps_line	init icps
	elseif itiestatus == 0 then
		aenv		cosseg 0, iatk, 1, idec, .5
		adyn_line	init idyn
		kcps_line	init icps
	elseif itiestatus == 1 then
		aenv		cosseg .5, idur / 2, 1, idur / 2, .5
		adyn_line	cosseg idyn_last, idur, idyn
		kcps_line	cosseg icps_last, idur, icps
	else
		aenv		cosseg .5, idur / 2, 1, idur / 2, 0
		adyn_line	cosseg idyn_last, idur, idyn
		kcps_line	cosseg icps_last, idur, icps
	endif

	idyn_last	= idyn
	icps_last	= icps

	iphs		= itie == 1 ? -1 : 0
	aout		oscili 1/3, kcps_line * kdrift, gitri, iphs

	aout		*= aenv * adyn_line
	$CORDELIA_OUT

	endin
