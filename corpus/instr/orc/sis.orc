; three_sisters -- mannequins inspired three sisters filter
; four audio ins (low, high, centre, all), four control params

	opcode three_sisters, aaaa, aaaakkkkk
ain_low, ain_high, ain_centre, ain_all, kfreq, kspan, kreso, kmix, kmode xin

; cutoffs: span pushes low/high apart in octaves around freq
klow_cf = kfreq * 2 ^ (-kspan)
khigh_cf = kfreq * 2 ^ (kspan)

; centre cutoffs depend on mode: crossover uses low/high, formant uses freq
kcentre_cf1 = (1 - kmode) * klow_cf + kmode * kfreq
kcentre_cf2 = (1 - kmode) * khigh_cf + kmode * kfreq

; --- LIMIT — if not it explodes
klow_cf 		limit klow_cf, 15, 19500
khigh_cf 	limit khigh_cf, 15, 19500

kcentre_cf1 limit kcentre_cf1, 15, 19500
kcentre_cf2 limit kcentre_cf2, 15, 19500

ain_low_sum = ain_low + ain_all
ain_high_sum = ain_high + ain_all
ain_centre_sum = ain_centre + ain_all

; --- low block: hp/lp/bp/br pair cascaded, same cutoff both stages ---
ahp1l, alp1l, abp1l, abr1l statevar ain_low_sum, klow_cf, kreso, 6
ahp2l, alp2l, abp2l, abr2l statevar alp1l, klow_cf, kreso, 6
alow_main = alp2l * (1 - kmode) + ahp2l * kmode
alow_out = alow_main + ahp1l * kmix

; --- high block: mirror of low, first stage is highpass ---
ahp1h, alp1h, abp1h, abr1h statevar ain_high_sum, khigh_cf, kreso, 6
ahp2h, alp2h, abp2h, abr2h statevar ahp1h, khigh_cf, kreso, 6
ahigh_main = ahp2h * (1 - kmode) + alp2h * kmode
ahigh_out = ahigh_main + alp1h * kmix

; --- centre block: static hp-then-lp routing, cutoffs differ by mode ---
ahp1c, alp1c, abp1c, abr1c statevar ain_centre_sum, kcentre_cf1, kreso, 6
ahp2c, alp2c, abp2c, abr2c statevar ahp1c, kcentre_cf2, kreso, 6
acentre_main = alp2c
acentre_out = acentre_main + (alp1c + ahp2c) * kmix

aall_out = (alow_out + ahigh_out + acentre_out)

	xout alow_out, ahigh_out, acentre_out, aall_out
	endop

#define sis_jit #jitter(1, .25/idur, 3/idur)#

	instr sis
	$CORDELIA_QUALITIEs
	$CORDELIA_RELEASE
	$CORDELIA_ENV(
		aenv cossegr 1, idur, .75, irel, 0
	)

imode    	init 1 ; mode(0=crossover,1=formant)

ain      	vco2 idyn, icps
ain_lo      vco2 idyn, icps*13/33
ain_hi      vco2 idyn/2, icps*13/11
ain_ce      vco2 idyn/2, icps*11/10

iatk			= (idur/16 > .005) ? idur/16 : .005

kcpf     = icps * cossegr(1, .005, 24*idyn, idur-.005, 4*idyn, irel, 2) + $sis_jit*(icps+icps*11/10)
kcpf		limit kcpf, 30, 17500
kspan    = .5 + idyn*1.75; + $sis_jit/4
kreso		= .5 + idyn
kreso		limit kreso, .5, 1.95
kmix		delayk k(aenv), idur/floor(random:i(16, 64))
kmix		+= $sis_jit/2
kmix		limit kmix, 0, 1

aout_lo, aout_hi, aout_ce, aout_all three_sisters ain_lo, ain_hi, ain_ce, ain, kcpf, kspan, kreso, kmix, imode

aout     = aout_all/8
aout		buthp aout, 20

	$CORDELIA_OUT
	endin
