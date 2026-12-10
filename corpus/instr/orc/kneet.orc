;#define kneet_cheby #1 - jitter(2, gkBEATf/8, gkBEATf)#
#define kneet_cheby(idx) 	#(icps+$idx/10)%1#
#define kneet_gain 			#1/64#

	instr kneet
	$CORDELIA_QUALITIEs
iatk init .005
if idur > 1.5 then
	iatk	init .045 + (1 - idyn) * .175	; the length isn't known yet: soft = slower
endif
	$CORDELIA_RELEASE
	$CORDELIA_ENV(
		aenv cossegr 0, iatk, 1, idur/2, .5, (idur/2)-iatk, .35, irel, 0
	)

a1		vco2 $kneet_gain, icps, 10 ; 10: square wave (no PWM, faster)
a2		vco2 $kneet_gain, icps*cosseg(11/10, p3, 3/4)+jitter(.05, 1/2, 1/24)
a3		vco2 $kneet_gain, icps*cosseg(3/2, p3, 3)

		$CORDELIA_JIT_TUNING_RATIO
a4		vco2 $kneet_gain, icps*kcordelia_tuning_ratio;*int(abs(6*jitter(1, gkBEATf/8, gkBEATf)))

ain	sum (a1 + a2 + a3)/2, a4*2

k1 = $kneet_cheby(1)
k2 = $kneet_cheby(2)
k3 = $kneet_cheby(3)
k4 = $kneet_cheby(4)
k5 = $kneet_cheby(5)
k6 = $kneet_cheby(6)
k7 = $kneet_cheby(7)

acheb		chebyshevpoly  ain, 0, k1, k2, k3, k4, k5, k6, k7
abal		balance2 acheb, ain

ilpt		init 1/icps
krvt		cosseg idur/12, idur, idur
acomb		comb abal, krvt, ilpt

icps_sub	= icps/2
until icps_sub > 20 do
	icps_sub *= 2
od
acomb		+= oscil3($kneet_gain, icps_sub)
aout		= acomb
ain		*= idyn
ain		*= $kneet_gain

	$CORDELIA_OUT
	endin
