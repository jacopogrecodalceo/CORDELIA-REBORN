/*
	fujic — 5-formant FOF voice, ariel basis

	gesture		each phrase blooms: it starts closed (towards "u") with grains
					dropping out (octaviation), then opens to its vowel
	vowel			gkfujic_form 0..1 chooses the vowel: u - o - a - e - i
	bloom			gkfujic_oct 0..1, how much the grains drop out at the start
	dynamics		soft = dark, breathy, wide formants
					loud = bright, upper formants come forward
	ties			legato glissando; vowel, bloom, vibrato continue
*/

; alto formants (freq Hz, level dB, bandwidth Hz), vowels u o a e i
gifujic_f[]	fillarray	325, 700, 2530, 3500, 4950,  450, 800, 2830, 3500, 4950,  800, 1150, 2800, 3500, 4950,  400, 1600, 2700, 3300, 4950,  350, 1700, 2700, 3700, 4950
gifujic_db[]	fillarray	0, -12, -30, -40, -64,  0, -9, -16, -28, -55,  0, -4, -20, -36, -60,  0, -24, -30, -35, -60,  0, -20, -30, -36, -60
gifujic_bw[]	fillarray	50, 60, 170, 180, 200,  70, 80, 100, 130, 135,  80, 90, 120, 130, 140,  60, 80, 120, 150, 200,  50, 100, 120, 150, 200

gifujic_rise	ftgen 0, 0, 1024, 19, .5, .5, 270, .5	; smooth grain attack

	instr fujic_control
gkfujic_form	rspline .95, .15, gkBEATf/8, gkBEATf/4
gkfujic_oct	rspline .65, .05, gkBEATf/8, gkBEATf/4
	endin
	alwayson("fujic_control")

; formant n (0..4) at vowel position kvow (0..4): freq, dB, bandwidth
opcode fujic_formant, kkk, kk
	kvow, kn xin
	kvow	= limit(kvow, 0, 4)
	ki		= min(int(kvow), 3)
	kx		= kvow - ki
	ka		= ki * 5 + kn
	kb		= ka + 5
	kf		= gifujic_f[ka] + (gifujic_f[kb] - gifujic_f[ka]) * kx
	kdb		= gifujic_db[ka] + (gifujic_db[kb] - gifujic_db[ka]) * kx
	kbw		= gifujic_bw[ka] + (gifujic_bw[kb] - gifujic_bw[ka]) * kx
	xout kf, kdb, kbw
endop

	instr fujic
	$CORDELIA_QUALITIEs

; once per phrase (skipped when tied)
tigoto SKIP_I
	iatk		= .02 + .12 * (1 - idyn) ^ 2 * random:i(.8, 1.2)
	irel		= .15 + .3 * idyn * random:i(.8, 1.2)
	aenv		cossegr 0, iatk, 1, irel, 0

	iphr		= max(idur, .3)		; the bloom takes the first note
	ktime		init 0
	ivow		= i(gkfujic_form) * 4	; this phrase's vowel
	ibloom		= i(gkfujic_oct)

	; vibrato: fades in after the attack, never quite regular
	ivibdel		= .25 + .3 * random:i(0, 1)
	kvibrate	= 5.2 + jspline(.4, .3, .8)
	kvib		= lfo(1, kvibrate)
	kjit		= jspline(4, 3, 9) + jspline(2, .1, .4)	; cents
	kshim		= 1 + jspline(.04, 4, 12)

	idyn_last	init idyn
	icps_last	init icps
SKIP_I:
	xtratim irel

	ktime		+= 1 / kr
	kph			= min(ktime / iphr, 1)
	kopen		= 1 - (1 - kph) ^ 2		; fast at first, settling

	itie, itiestatus	tie_status
	igl		= min(.09, idur/3) ; glide time, set to idur for full-length glissandi

	if itiestatus == -1 || itiestatus == 0 then
		adyn_line	init idyn
		kcps_line	init icps
	else
		adyn_line	cosseg idyn_last, igl, idyn
		kcps_line	cosseg icps_last, igl, icps
	endif

	idyn_last	= idyn
	icps_last	= icps

	kdyn		= k(adyn_line)
	kvibdepth	= 22 * limit((ktime - ivibdel) / .6, 0, 1)	; cents
	kfund		= kcps_line * cent(kvib * kvibdepth + kjit)

	; vowel: from closed "u" to this phrase's vowel
	kvow		= ivow * (.35 + .65 * kopen)
	; bloom: grains drop out at the start, fill in as it opens
	koct		= ibloom * 1.2 * (1 - kopen)
	; tilt: soft voices lose their upper formants
	ktilt		= 1.5 - .8 * kdyn
	kbwmul		= 1.6 - .6 * kdyn
	kdurg		= max(.02, 2 / kcps_line)	; long enough grains for low notes

	kf1, kdb1, kbw1	fujic_formant kvow, 0
	kf2, kdb2, kbw2	fujic_formant kvow, 1
	kf3, kdb3, kbw3	fujic_formant kvow, 2
	kf4, kdb4, kbw4	fujic_formant kvow, 3
	kf5, kdb5, kbw5	fujic_formant kvow, 4
	kf1			= max(kf1, kfund * 1.05)	; F1 never below the fundamental

tigoto SKIP_F
	a1	fof2 ampdb(kdb1 * ktilt), kfund, kf1, koct, kbw1 * kbwmul, .003, kdurg, .007, 64, gisine, gifujic_rise, 3600, 1, 0
	a2	fof2 ampdb(kdb2 * ktilt), kfund, kf2, koct, kbw2 * kbwmul, .003, kdurg, .007, 64, gisine, gifujic_rise, 3600, 1, 0
	a3	fof2 ampdb(kdb3 * ktilt), kfund, kf3, koct, kbw3 * kbwmul, .003, kdurg, .007, 64, gisine, gifujic_rise, 3600, 1, 0
	a4	fof2 ampdb(kdb4 * ktilt), kfund, kf4, koct, kbw4 * kbwmul, .003, kdurg, .007, 64, gisine, gifujic_rise, 3600, 1, 0
	a5	fof2 ampdb(kdb5 * ktilt), kfund, kf5, koct, kbw5 * kbwmul, .003, kdurg, .007, 64, gisine, gifujic_rise, 3600, 1, 0
	anoise	rand 1
SKIP_F:

	avoice		= (a1 + a2 + a3 + a4 + a5) * kshim

	; breath: noise through the 2nd and 3rd formants, mostly when soft
	abreath		= butbp(anoise, kf2, kbw2 * 3) + butbp(anoise, kf3, kbw3 * 3) * .5
	avoice		+= abreath * .025 * (1.2 - kdyn)

	; brightness opens with the dynamic and over the phrase
	kfreq		= limit(kcps_line * 4 + 1200 + 9000 * kdyn * (.4 + .6 * kopen), 400, 18000)
	aout		moogladder2 avoice, kfreq, .1, itie

	; FOF gets louder with pitch (more grains per second): keep the register even
	kreg		= limit((kcps_line / 220) ^ -.6, .25, 2)
	aout		*= aenv * adyn_line * kreg * .5
	$CORDELIA_OUT

	endin
