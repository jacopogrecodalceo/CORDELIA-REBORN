/*
	acid_ladder.orc
	4-pole ladder (303-ish) lowpass table, frames = resonance 0 -> 3.96, mode 2 (original phase), fixed pos .85, drive 14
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

; 4-pole ladder: H(s) = 1 / ((1 + s)^4 + k), s = j h / 24
opcode wt_ladder, i, ii
   ifr, iflen xin
   ift ftgen 0, 0, ifr * iflen, -2, 0
   ihn = iflen / 2
   iframe = 0
   while iframe < ifr do
      ispec[] init iflen
      ik = 3.96 * (iframe / (ifr - 1)) ^ 0.7
      ih = 0
      while ih <= ihn do
         iw = ih / 24
         imag = (1 + iw * iw) ^ 2
         ith = 4 * taninv(iw)
         ire = imag * cos(ith) + ik
         iim = imag * sin(ith)
         iden = ire * ire + iim * iim
         if ih == 0 then
            ispec[0] = ire / iden
         elseif ih == ihn then
            ispec[1] = ire / iden
         else
            ispec[2 * ih] = ire / iden
            ispec[2 * ih + 1] = -iim / iden
         endif
         ih += 1
      od
      wt_spec_frame ispec, ift, iframe, iflen, 0
      iframe += 1
   od
   xout ift
endop

giacid_ladder wt_ladder giacid_fr, giacid_flen


instr acid_ladder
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
	kpos		= .85

tigoto SKIP_F
	aout		filter_table avco, kcut, 0, 1, kpos, 2, giacid_ladder, giacid_flen
SKIP_F:
	aout		= tanh(aout * aenv * adyn_line * 14) * .4
	$CORDELIA_OUT
	endin
