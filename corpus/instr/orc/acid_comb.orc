/*
	acid_comb.orc
	metallic notch comb table with high tilt, spacing widens across frames, mode 0, slow pos sweep, drive 10
	ariel basis: ties = legato + slide, envelopes not retriggered inside a tie
	needs filter_table (plugin or UDO)
*/

; shared by all acid_*.orc files, defined only once
#ifndef ACID_SHARED
#define ACID_SHARED ##

giacid_flen = 2048
giacid_fr = 32

; one frame from samples: optional DC removal, normalised to peak 1
opcode wt_wave_frame, 0, i[]iiii
   iwave[], ift, iframe, iflen, irmdc xin
   idc = 0
   if irmdc == 1 then
      isum = 0
      ismp = 0
      while ismp < iflen do
         isum += iwave[ismp]
         ismp += 1
      od
      idc = isum / iflen
   endif
   ipk = 0
   ismp = 0
   while ismp < iflen do
      ipk = max(ipk, abs(iwave[ismp] - idc))
      ismp += 1
   od
   ipk = (ipk > 0 ? ipk : 1)
   ismp = 0
   while ismp < iflen do
      tableiw (iwave[ismp] - idc) / ipk, iframe * iflen + ismp, ift
      ismp += 1
   od
endop

; one frame from a packed spectrum ([0] DC, [1] nyquist, then re/im)
opcode wt_spec_frame, 0, i[]iiii
   ispec[], ift, iframe, iflen, irmdc xin
   iwave[] rifft ispec
   wt_wave_frame iwave, ift, iframe, iflen, irmdc
endop

#end

; notch comb with high tilt, spacing 3 -> 48 harmonics
opcode wt_comb, i, ii
   ifr, iflen xin
   ift ftgen 0, 0, ifr * iflen, -2, 0
   ihn = iflen / 2
   ipi = 4 * taninv(1)
   iframe = 0
   while iframe < ifr do
      ispec[] init iflen
      id = 3 * 16 ^ (iframe / (ifr - 1))
      ih = 1
      while ih < ihn do
         ia = 0.03 + abs(cos(ipi * ih / id)) ^ 8
         ia *= (ih / 24) ^ 0.5 * exp(-ih / 300)
         ispec[2 * ih] = 0
         ispec[2 * ih + 1] = -ia
         ih += 1
      od
      wt_spec_frame ispec, ift, iframe, iflen, 1
      iframe += 1
   od
   xout ift
endop

giacid_comb wt_comb giacid_fr, giacid_flen


instr acid_comb
	$CORDELIA_QUALITIEs

; once per phrase: envelopes and analog tolerances (skipped when tied)
tigoto SKIP_I
	iatk		= .002 + .02 * (1 - idyn) ^ 2 * random:i(.8, 1.2)
	idec		= .12 + .35 * (1 - idyn) * random:i(.8, 1.2)
	isus		= .6 + .2 * idyn
	irel		= .05 + .1 * idyn * random:i(.8, 1.2)
	ifdec		= .08 + .25 * (1 - idyn) ; accents close faster, like a 303

	aenv		cossegr 0, iatk, 1, idec, isus, irel, 0
	kfenv		cossegr 0, iatk*.5, 1, ifdec, .15, irel*.8, 0

	kdrift	= cent(jspline(4, .07, .3))

	idyn_last	init idyn
	icps_last	init icps

SKIP_I:
	xtratim irel

	itie, itiestatus	tie_status
	igl		= min(.06, idur/3) ; slide time, set to idur for full-length glissandi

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
	ktime		= times:k()
	avco		vco2 .5, kcps_line * kdrift, itie
	kcut		= limit((120 + kcps_line) * 2 ^ ((2.5 + 1.5 * kdyn) * kfenv + .8 * sin(2 * $M_PI * .05 * ktime)), 20, 18500)
	kpos		= .5 + .5 * sin(2 * $M_PI * .09 * ktime)

tigoto SKIP_F
	aout		filter_table avco, kcut, 0, 1, kpos, 0, giacid_comb, giacid_flen
SKIP_F:
	aout		= tanh(aout * aenv * adyn_line * 10) * .4
	$CORDELIA_OUT
	endin
