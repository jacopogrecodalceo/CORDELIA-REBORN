/* 
~idi di luglio 2026
coming from another synth icreated working on cordelia reborn
è rimasto nel cuore, come argilla secca sugli scogli
*/
gilatte_two_pi init 2 * $M_PI
gilatte_drive  init 3
gklatte_choices[] fillarray -1, 1
gklatte_quant init .45
	instr latte
	$CORDELIA_QUALITIEs
	$CORDELIA_RELEASE
	$CORDELIA_ENV(
		aenv cossegr 0, .005, 1, idur/2, .5, (idur/2)-.005, .35, irel, 0
	)


istretch init (icps%1);.75                 ; 0 .. 1, how far the tube is stretched at the attack

kphase chnget "heart"
ktime tab kphase, giasine, 1
ktime divz ktime, 1000, 0

kspring_tube  = exp(-ktime * 4) * cos(gilatte_two_pi * 3.5 * ktime)

; late vibrato, comes in after the spring has settled
kvib_depth 	linseg 0, .15, 0, 0.3, 0.35
kvib 			lfo kvib_depth, .025

kfreq 		= icps + kvib

; supersaw + sub square
asaw1 vco2 1, kfreq * cent(-14)
asaw2 vco2 1, kfreq * cent(-7)
asaw3 vco2 1, kfreq
asaw4 vco2 1, kfreq * cent(7)
asaw5 vco2 1, kfreq * cent(14)
asub  vco2 1, kfreq * .5, 10
asrc = (asaw1 + asaw2 + asaw3 + asaw4 + asaw5) * .12 + asub * .25

; elastic tube geometry
kdiam_max = limit(3 + istretch * 3.5 * kspring_tube, .4, 7)
kcav_nb   = 0.8 + 0.6 * istretch * kspring_tube

ktime divz ktime, 100, 0
kdiam_min    = .3 ;diameter min (cm)                 0 .. 5
kcav_rate    = .6/100+ktime ;cavities change rate (Hz)         -1 .. 1
kdet_b_nb    = 2.5 ;detail B number                   0.5 .. 8
kdet_b_rate  = -1.3/100+ktime ;detail B change rate (Hz)         -4 .. 4
kmix_ab      = .45 ;mix A / B                         0 .. 1

kdet_c_nb    = 3 ;detail C number                   0.5 .. 8
kdet_c_rate  = .75/100+ktime ;detail C change rate (Hz)         -4 .. 4
kmix_bc      = .5;mix Bb / Bc                       0 .. 1
kmod_nb      = 1.2 ;modulator number                  0.5 .. 5
kmod_rate    = .02/100+ktime ;modulator change rate (Hz)        -4 .. 4

klength      = 9 ;section grouping length           1 .. 10  (integer)
kctrl_ms     = 2 ;control period (ms)               0.1 .. 100

kcav_rate    = kcav_rate*gklatte_choices[(ich-1)%2] ;cavities change rate (Hz)         -1 .. 1
kdet_b_nb    = kdet_b_nb*gklatte_choices[(ich-1)%2] ;detail B number                   0.5 .. 8
kdet_b_rate  = kdet_b_rate*gklatte_choices[(ich-1)%2] ;detail B change rate (Hz)         -4 .. 4

kdet_c_rate  = kdet_c_rate*gklatte_choices[(ich-1)%2] ;detail C change rate (Hz)         -4 .. 4
kmod_rate    = kmod_rate*gklatte_choices[(ich-1)%2] ;modulator change rate (Hz)        -4 .. 4

ar 				lattice asrc, kdiam_min, kdiam_max,
               kcav_nb, kcav_rate,
               kdet_b_nb, kdet_b_rate, kmix_ab,
               kdet_c_nb, kdet_c_rate, kmix_bc,
               kmod_nb, kmod_rate,
               gklatte_quant, klength, kctrl_ms; [, isections]

ar *= idyn/4
; saturation + envelope
aout = tanh(ar * gilatte_drive) / tanh(gilatte_drive)

	$CORDELIA_OUT
	endin
