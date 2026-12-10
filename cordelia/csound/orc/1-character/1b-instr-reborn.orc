/* -------------------------------------------------------------------------- */
/*                               CORDELIA REBORN                              */
/* -------------------------------------------------------------------------- */
#define CORDELIA_QUALITIEs #
idur			init abs(p3)
idyn			init p4
ienv			init p5
icps			init p6
ich			init p7
Sinstr_out	init p8
#

#define CORDELIA_RELEASE #
if idur < 1 then
	irel_jit random .85, .95
else
	irel_jit random .5, .35
endif
irel 		init idur*irel_jit
			xtratim irel
#

#define CORDELIA_ENV(custom_env) #
if ienv == 0 then
	$custom_env
else
	aenv	cordelia_envgen ienv, idur, irel
endif
#

#define CORDELIA_OUT #
aout	*= aenv
chnmix aout, sprintf("%s_%i", Sinstr_out, ich)
#

#define CORDELIA_JIT_TUNING_RATIO #
/* i.e.
gipto_diat ftgen 0, 0, 0, -2, \
0	1		2	3	 4  ..
7, 2/1, A4, 69, 1, 10/9, 6/5, 4/3, 3/2, 5/3, 9/5, 2/1
*/
ituning								i gktuning
iscala_len							tab_i 0, ituning
ift_off								init 4
;itun_len				init iscala_len - 4 ; 4 is the offset to get the length from the ftgen tuning
ktun_idx								= abs(jitter(1, gkBEATf, gkBEATf/8))
kcordelia_tuning_ratio			tab (ktun_idx*(iscala_len+1))+ift_off, ituning
#

#define CORDELIA_SCHEDULE(instr_name) #
	schedule $instr_name, 0, idur, idyn, ienv, icps, ich, Sinstr_out
#

#define CORDELIA_BEGIN_INSTR(instr_name) #
	instr $instr_name
$CORDELIA_QUALITIEs($instr_name)
#

#define CORDELIA_CPS_HI_LIMIT #
until icps < giINSTR_CPS_HI_LIMIT do
	icps	init icps/2
od
#

#define CORDELIA_DCBLOCK #
aout buthp aout, 20
#

#define CORDELIA_SAMP_OUT #
indx				init ich - 1
ifile_nchnls	filenchnls Spath
ilimit			max ifile_nchnls, ginchnls
ifile_ch   		init (indx % (ifile_nchnls <= ginchnls ? ifile_nchnls : ginchnls)) + 1
ain 				= ains[ifile_ch-1]
#
