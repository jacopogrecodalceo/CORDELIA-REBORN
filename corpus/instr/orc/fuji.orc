
	instr fuji_control
gkfuji_form	rspline .95, .15, gkBEATf/8, gkBEATf/4
gkfuji_oct	rspline .65, .05, gkBEATf/8, gkBEATf/4
	endin
	alwayson("fuji_control")

	instr fuji
	$CORDELIA_QUALITIEs
	$CORDELIA_RELEASE
	$CORDELIA_ENV(
		aenv cossegr 1, idur, .75, irel, 0
	)

kris 		init .0035
kdur 		init .0095
kdec 		init .0075

iolaps	init icps * idur

ifna		init gisine  ; Sine wave
if ienv==0 then
	ienv init giasine
endif
ifnb init ienv  ; Straight line rise shape

itotdur		init idur

kphs		= 1  ; No phase modulation (constant kphs)

kfund		= icps+random:i(-icps/1000, icps/1000)
;kform		cosseg icps, idur, icps*(1+(idyn)*idur)
kform		= icps+(table3(line:k(0, idur, 1), ienv, 1)*gkfuji_form*idur)

koct		= gkfuji_oct*idur*(1-table3(line:k(0, idur, 1), ienv, 1))
;koct		= idur*(table3(line:k(0, idur, 1), ienv, 1))

kband		= (1-(idyn))*(16+idur);line 60, idur, 25
kgliss		= idyn;line p16, p3, p17

aout    fof2    idyn, kfund, kform, \
		koct, kband, kris, kdur, \
		kdec, iolaps, ifna, \
		ifnb, itotdur, kphs, kgliss

kfreq		cosseg (icps*48)+(icps*idyn), idur, (icps*256)+(icps*idyn)
;kfreq		= (icps*(9*idyn))+(table3(cosseg:k(0, idur, 1), ienv, 1)*((64*idyn*3.5)*icps))

;kfreq		= (icps*16)+((koct*icps)*16)

kfreq		limit kfreq, 7500, 19500

aout		moogladder2 aout, kfreq, idyn

	$CORDELIA_OUT

	endin
