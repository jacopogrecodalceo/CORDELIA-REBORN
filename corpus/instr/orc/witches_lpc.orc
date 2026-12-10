; 361007
; witches reborn, with noise and more control

gkwitches_lpc_idx		init 3 ;index parameter for witches_lpc instr

	instr witches_lpc
Sinstr	init "witches_lpc_instr"
	$CORDELIA_QUALITIEs

idx		init i(gkwitches_lpc_idx)
idetune 	init 0

	schedule Sinstr, 0, 													idur, idyn,			ienv,				icps,							ich, Sinstr_out, idx
	schedule Sinstr, random:i(idur/16, (idur/16)*2),			idur, idyn/3,		ienv,				(icps*2)+idetune, 		ich, Sinstr_out, idx
	schedule Sinstr, random:i(idur/12, (idur/12)*2),			idur, idyn/5,		ienv, 			(icps*3)+(idetune*2), 	ich, Sinstr_out, idx

	schedule Sinstr, random:i(idur/5, (idur/5)*2),				idur, idyn/12,		ienv, 			(icps*7)+(idetune*2), 	ich, Sinstr_out, idx
	schedule Sinstr, random:i(idur/3, (idur/3)*2),				idur, idyn/16,		ienv, 			(icps*11)+(idetune*3),	ich, Sinstr_out, idx

	turnoff
	endin


	instr witches_lpc_instr
	$CORDELIA_QUALITIEs
iatk	init .145 + (1 - idyn) * .375	; the length isn't known yet: soft = slower
if iatk < (idur/2)-iatk then
	iatk init .005
endif
	$CORDELIA_RELEASE
	$CORDELIA_ENV(
		aenv cossegr 0, iatk, 1, idur/2, .5, (idur/2)-iatk, .35, irel, 0
	)
	idx 		init p9

/* -------------------------------------------------------------------------- */
/*                                    heart                                   */
/* -------------------------------------------------------------------------- */
kvib_amp				cosseg .5, idur, 1.5
kvib_freq			cosseg 3/2, idur, 3
kvib_amp_jit		cosseg 1/8, idur, 1
kvib_freq_jit		= 1/3
kvib_amp_rate_min = 3
kvib_amp_rate_max = 5
kvib_cps_rate_min = 3
kvib_cps_rate_max = 5

kcps_vib			vibrato kvib_amp, kvib_freq, kvib_amp_jit, kvib_freq_jit, kvib_amp_rate_min, kvib_amp_rate_max, kvib_cps_rate_min, kvib_cps_rate_max, gisine
kcar 				= int(limit(idur, 1, 3));+jitter(.05, 1/24, 1/32)
amod 				= 1;+jitter(.015, 1/idur, 2)
kdx				= idx;+cosseg(0, idur, idx)
aosc				foscili idyn, icps+kcps_vib, kcar, amod, kdx, gisaw

kprd				init 64
isize				init 512
iord				init 24
kcfs[], krms, kerr, kf lpcanal aosc, 1, kprd, isize, iord ,gihanning
aout				allpole aosc*krms*kerr, kcfs

itrem_cps		init icps
until itrem_cps < 3 do
	itrem_cps /= 2
od

ktrem_amp				= 1/6
ktrem_freq			cosseg 1.5, idur/2, itrem_cps, idur/2, 3
ktrem_amp_jit		cosseg 1/8, idur, 1
ktrem_freq_jit		= 1/3
ktrem_amp_rate_min = 3
ktrem_amp_rate_max = 5
ktrem_cps_rate_min = 3
ktrem_cps_rate_max = 5

kdyn_trem			vibrato ktrem_amp, ktrem_freq, ktrem_amp_jit, ktrem_freq_jit, ktrem_amp_rate_min, ktrem_amp_rate_max, ktrem_cps_rate_min, ktrem_cps_rate_max, gisine

aout				*= .5+kdyn_trem*cosseg(0, idur, 1)
aout				*= 3
;aout				zdf_ladder aout, limit(650+11500*idyn, 15, 17500), 9.5+jitter(3.5, 1/8, 1/32)

	$CORDELIA_OUT
	endin
