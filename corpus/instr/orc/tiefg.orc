
gitiefg_flen init 2048
; demo table: 32 frames, a resonant formant sweeping from harmonic 8
; to harmonic 72 over a soft 1/h floor, plus a weaker second formant
ifr = 32
gitiefg_wt ftgen 0, 0, ifr * gitiefg_flen, -2, 0
ihn = gitiefg_flen / 2
iframe = 0
while iframe < ifr do
	ispec[] init gitiefg_flen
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
	while ismp < gitiefg_flen do
		tableiw iwave[ismp], iframe * gitiefg_flen + ismp, gitiefg_wt
		ismp += 1
	od
	iframe += 1
od

	instr tiefg_control
kalive init 0
gktiefg_cut = 1500*2 ^ (lfo(2, 1/24))
gktiefg_pos = .5 + lfo(.5, 1/64)
gktiefg_res = .5 + lfo(.5, 1/48)
if active:k("tiefg") == 0 then
	kalive += 1
	if kalive > kr*30 then
		gktiefg_on = 0
		turnoff
	endif
else
	kalive = 0
endif
	endin

gktiefg_on init 0
gitiefg_mode init 3 ; from 0 to 3

	instr tiefg
	$CORDELIA_QUALITIEs

; these values are skipped if tied
tigoto SKIP_I
	iatk				init .05
	irel				init 1
						xtratim irel

SKIP_I:

	itie, itiestatus	tie_status

	if 		itiestatus == -1 then
		;prints "SINGLE NOTE\n"

		aenv				cossegr 0, iatk, 1, idur/2, .5, (idur/2)-iatk, .35, irel, 0
		adyn_line		init idyn
		kcps_line		init icps

	elseif itiestatus == 0 then
		;prints "TIED: INITIAL NOTE\n"

		aenv				cosseg 0, iatk, 1
		adyn_line		init idyn
		kcps_line		init icps

		idyn_last		init idyn
		icps_last		init icps

	elseif itiestatus == 1 then
		;prints "TIED: MIDDLE NOTE\n"

		aenv				init 1
		adyn_line		cosseg idyn_last, idur, idyn
		kcps_line		cosseg icps_last, idur, icps

		idyn_last		init idyn
		icps_last		init icps

	elseif itiestatus == 2 then
		;prints "TIED: END NOTE\n"
		irel init idur/2
			xtratim irel
		aenv				cossegr 1, idur/2, .5, idur/2, .35, irel, 0
		adyn_line		cosseg idyn_last, idur, idyn
		kcps_line		cosseg icps_last, idur, icps

	endif

if i(gktiefg_on) == 0 then
	gktiefg_on init 1
	schedule "tiefg_control", 0, -1
endif

tigoto SKIP_K
	; if it is TIED note skip this
	kdet		= jspline(1 - cent(25), 3, 1/3)

SKIP_K:

	asaw		= vco2(1/3, kcps_line, itie)
	asaw		+= vco2(1/3, kcps_line*3/2, itie)
	asaw		+= vco2(1/3, kcps_line*2*(1+kdet), itie)
	asaw		+= .05 * pinker()

tigoto SKIP_F
	aout		filter_table asaw, limit(gktiefg_cut*(1+k(adyn_line)), 20, 18500), gktiefg_res, 1, gktiefg_pos, gitiefg_mode, gitiefg_wt, gitiefg_flen
SKIP_F:
	aout		= aout*aenv*adyn_line
	$CORDELIA_OUT

	endin