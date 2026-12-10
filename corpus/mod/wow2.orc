; CORDELIA INIT: p1=8, p2=1

/*
the original cordelia wow, i think i missed that millisecond delay was
second.. so this way it's kind of difficult — tried to make different in wow
*/

	opcode cordelia_wow2, a, akk
	ain, kfactor, kwet xin

idel_max		init 15

; subtle wow/flutter LFO
idepth1		init 4.5					
irate1 		init 1/12
amod1 		oscili idepth1+jitter(1, 1/8, 1/32), irate1

idepth2		init 2.5					
irate2 		init 1/4
amod2 		oscili idepth2+jitter(.5, 1/8, 1/32), irate2

amod 			= amod1 + amod2

awow 			vdelay ain*kwet, .015 + amod*a(kfactor), idel_max

aout			= ain*(1-kwet) + awow

	xout aout
	endop


