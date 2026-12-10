gktiefl_on			init 0

gktiefl_diam_min	init 4		;diameter min (cm)                 0 .. 5
gktiefl_diam_max	init 6.5		;diameter max (cm)                 0 .. 7
gktiefl_cav_nb		init .25		;cavities smoothness / number      0.2 .. 2
gktiefl_cav_rate	init 1/24	;cavities change rate (Hz)         -1 .. 1
gktiefl_det_b_nb	init 8		;detail B number                   0.5 .. 8
gktiefl_det_b_rate	init 1	;detail B change rate (Hz)         -4 .. 4
gktiefl_mix_ab		init 0		;mix A / B                         0 .. 1
gktiefl_det_c_nb	init 8		;detail C number                   0.5 .. 8
gktiefl_det_c_rate	init 0	;detail C change rate (Hz)         -4 .. 4
gktiefl_mix_bc		init 0		;mix Bb / Bc                       0 .. 1
gktiefl_mod_nb		init 1		;modulator number                  0.5 .. 5
gktiefl_mod_rate	init 1/24	;modulator change rate (Hz)        -4 .. 4
gktiefl_quant		init 5		;diameter quantize step (cm)       0 .. 1   (off below 0.05)
gktiefl_length		init 1		;section grouping length           1 .. 10  (integer)
gktiefl_ctrl_ms	init 50		;control period (ms)               0.1 .. 100

	instr tiefl_control
kalive init 0
; modulate the gktiefl_ vars here, e.g.
; gktiefl_mix_ab = .5 + lfo(.5, 1/32)
if active:k("tiefl") == 0 then
	kalive += 1
	if kalive > kr*30 then
		gktiefl_on = 0
		turnoff
	endif
else
	kalive = 0
endif
	endin

	instr tiefl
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

; launch the control instr only once, even for chords
if i(gktiefl_on) == 0 then
	gktiefl_on init 1
	schedule "tiefl_control", 0, -1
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
aout		lattice asaw, gktiefl_diam_min, gktiefl_diam_max,
				gktiefl_cav_nb, gktiefl_cav_rate,
				gktiefl_det_b_nb, gktiefl_det_b_rate, gktiefl_mix_ab,
				gktiefl_det_c_nb, gktiefl_det_c_rate, gktiefl_mix_bc,
				gktiefl_mod_nb, gktiefl_mod_rate,
				gktiefl_quant, gktiefl_length, gktiefl_ctrl_ms ; [, isections]
SKIP_F:
	aout		= aout*aenv*adyn_line
	$CORDELIA_OUT

	endin