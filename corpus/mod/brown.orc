; CORDELIA INIT: p1=.125, p2=.5


	opcode cordelia_brown_del_op, a, akki
	ain, kdel_time, kbrown_jit, imax_del xin 

adel					init 0
kfb					= .5 + (kbrown_jit)*.45
ain_fb				= ain + (adel * kfb)
aout					vdelay3 ain_fb*samphold:a(phasor:a(1/4), lfo(1, 3+jitter(1, 1, 1/8), 3)), kdel_time, imax_del

	xout aout
	endop

	opcode cordelia_brown_del, a, akk
	ain, kdel_range, kwet xin

	setksmps 1

imax_del		init 3500

kdel_range	*= 1000

kbrown_jit			jitter2 1, 0.05, 0.3, 0.1, 1.5, 0.02, 0.7

kdel_time			= kdel_range*1.65 + kbrown_jit*kdel_range
kdel_time			limit kdel_time, 5, imax_del-100

adel					cordelia_brown_del_op ain*kwet, kdel_time, kbrown_jit, imax_del

adel_q1				cordelia_brown_del_op ain*kwet, kdel_time*3+jitter(.15, 1, 1/8), (1-kbrown_jit), imax_del
adel_q2				cordelia_brown_del_op ain*kwet, kdel_time/2+jitter(.05, 1, 1/8), (1-kbrown_jit), imax_del

aout_del				sum adel/3, adel_q1/3/2, adel_q2/3

aout					sum ain*(1-kwet), aout_del

	xout aout
	endop
