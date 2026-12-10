/* 
*/

gSluneperc_path 	init "/Users/j/Documents/PROJECTs/CORDELIA/_INSTR/sonvs/lunefoglie.wav"
giluneperc_chs		filenchnls gSluneperc_path
giluneperc_len		filelen gSluneperc_path

	instr luneperc
p3 /= 4
	$CORDELIA_QUALITIEs
	/* $CORDELIA_RELEASE
	$CORDELIA_ENV(
		aenv cossegr 0, .005, 1, idur/2, .5, (idur/2)-.005, .35, irel, 0
	) */

iatk		init random(1, 3)/1000
idec1    init random(5, 15)/1000
isus1    random .85, .75
idec2    init random(75, 95)/1000
isus2    random .25, .145
irel		init random(150, 195)/1000
			xtratim irel

aenv		= expsegr:a(.005, iatk, 1, idec1, isus1, idec2, isus2, irel, .005)

istart  	init (icps%1)*(giluneperc_len-idur-irel)
ains[]   diskin gSluneperc_path, 1, istart
aout     = ains[(ich-1)%giluneperc_chs]

aout     chebyshevpoly  aout, 0, .05, .15, -.95, .25
aout		*= aenv
aout		*= idyn
ahpf     K35_hpf aout, 1500+random(-250, 250), 5+random(-1.5, 1.5), 1, 1.15
aout     buthp aout, 20

	chnmix aout+ahpf*4, sprintf("%s_%i", Sinstr_out, ich)
	endin
