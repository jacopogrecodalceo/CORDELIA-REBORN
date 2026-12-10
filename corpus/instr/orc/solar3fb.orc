/* 
~inizio ottobre
*/

gisolar3fb_dyn init 1/6
	instr solar3fb_control
	gksolar3fb_shape rspline 0, 1, 1, 1/32
	
	if active:i("solar3fb")==0 then
		turnoff
	endif
	
	endin

	instr solar3fb

	if active:i("solar3fb_control")==0 then
		schedule "solar3fb_control", 0, -1
	endif

Sinstr init "solar3fb_instr"
	$CORDELIA_QUALITIEs
iatk init .005
if idur > 1.5 then
	iatk	init .045 + (1 - idyn) * .375	; the length isn't known yet: soft = slower
endif
	$CORDELIA_RELEASE
	$CORDELIA_ENV(
		aenv cossegr 0, .05, 1, idur/2, .5, (idur/2)-.05, .35, irel, 0
	)

	aosc vco340 icps, gksolar3fb_shape, 4, -1; [, idrift]

	; filter values bound to icps and idyn
	ipitch	= octcps(icps) - octcps(A4)		; octaves from C4
	idyncv	= idyn ^ 1.7					; soft notes stay dark
	icut	= limit(cpsoct(octcps(400) + .5 * ipitch + 3 * idyncv), 20, sr * .4)
	idrv	= 1.5 * (1 + idyncv) * 2 ^ (-.15 * ipitch)
	ihigh	= limit((octcps(icut) - octcps(2000)) / 2, 0, 1)
	ires	= limit(.6 * (1 - .3 * ihigh) * (1 + .2 * idyncv), 0, 1)
	ifb	= limit(.2 * (1 - .5 * idyncv), 0, max(.95 - ires, 0))
	;ifb	= 1-idyn
	igrit	= limit(.3 * 2 ^ (-.3 * ipitch) * (1 + .2 * idyncv), 0, 1)
	ilev	= (1 + .5 * ires) / sqrt(idrv)

	afilt	init 0
	afilt	polivoks_vcf (aosc + afilt * ifb)*gisolar3fb_dyn, icut, ires, 0, idrv, igrit, ilev
	aout sum aosc*gisolar3fb_dyn, afilt/2

	$CORDELIA_OUT

	endin