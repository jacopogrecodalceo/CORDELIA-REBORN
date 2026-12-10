
gitief_flen init 2048
; demo table: 32 frames, a resonant formant sweeping from harmonic 8
; to harmonic 72 over a soft 1/h floor, plus a weaker second formant
ifr = 32
gitief_wt ftgen 0, 0, ifr * gitief_flen, -2, 0
ihn = gitief_flen / 2
iframe = 0
while iframe < ifr do
	ispec[] init gitief_flen
	ic = 8 * 9 ^ (iframe / (ifr - 1))
	ih = 1
	while ih < ihn do
		ilg = log2(ih)
		ia = 0.08 / ih ^ 0.6
		ia += exp(-0.5 * ((ilg - log2(ic)) / 0.18) ^ 2)
		ia += 0.4 * exp(-0.5 * ((ilg - log2(ic * 2.7)) / 0.12) ^ 2)
		ispec[2 * ih] = 0
		ispec[2 * ih + 1] = -ia
		ih += 1
	od
	iwave[] rifft ispec
	ismp = 0
	while ismp < gitief_flen do
		tableiw iwave[ismp], iframe * gitief_flen + ismp, gitief_wt
		ismp += 1
	od
	iframe += 1
od

gitief_mode init 3 ; from 0 to 3

	instr tief
	$CORDELIA_QUALITIEs
	$CORDELIA_RELEASE
	$CORDELIA_ENV(
		aenv cossegr 0, .05, 1, idur/2, .5, (idur/2)-.05, .35, irel, 0
	)

asaw = vco2(1/3, icps) + vco2(1/3, icps*3/2) + vco2(1/3, icps*2+jspline(icps*2-icps*2*cent(25), 3, 1/3))
asaw += .05 * pinker()

kcf cossegr icps, idur, icps*cent(1400), irel, icps*2
kres = idyn + jspline(.95-idyn, 1/idur, .5/idur)
kpos cossegr 0, idur, 1, irel, 0
	
aout filter_table asaw, limit(kcf*(1+idyn), 20, 18500), kres, 1, kpos, gitief_mode, gitief_wt, gitief_flen
	
isaw_lvl random 48, 64
aout sum aout, asaw/(isaw_lvl*expsegr(1, idur/2, 2, idur, 2, irel, isaw_lvl))
;	aout = alo
aout *= aenv
	$CORDELIA_OUT
	endin
