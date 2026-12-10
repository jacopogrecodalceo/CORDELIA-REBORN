/* 
~inizio ottobre
*/
gisolar3_dyn init 1/8
	instr solar3_control
	gksolar3_shape rspline 0, 1, 1, 1/32
	
	if active:i("solar3")==0 then
		turnoff
	endif
	
	endin

	instr solar3

	if active:i("solar3_control")==0 then
		schedule "solar3_control", 0, -1
	endif

Sinstr init "solar3_instr"
	$CORDELIA_QUALITIEs
iatk init .005
if idur > 1.5 then
	iatk	init .045 + (1 - idyn) * .375	; the length isn't known yet: soft = slower
endif
	$CORDELIA_RELEASE
	$CORDELIA_ENV(
		aenv cossegr 0, .05, 1, idur/2, .5, (idur/2)-.05, .35, irel, 0
	)

	aosc vco340 icps, gksolar3_shape, 4, -1; [, idrift]

	; filter values bound to icps and idyn
	ipitch	= octcps(icps) - octcps(A4)		; octaves from C4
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
	kcut	= limit(cpsoct(octcps(icut) + icutofs + ksettle + kcutj), 20, sr * .4)
	kres	= limit(ires * iresofs * (1 + kresj), 0, 1)
	kdrv	= idrv * idrvofs * (1 + kdrvj)
	kgrit	= limit(igrit * (1 + kgritj), 0, 1)
	klev	= (1 + .5 * kres) / sqrt(kdrv)

	aout	polivoks_vcf aosc*gisolar3_dyn, kcut, kres, 0, kdrv, kgrit, klev

	$CORDELIA_OUT

	endin