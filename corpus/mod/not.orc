; CORDELIA INIT: p1=.5

gkcordelia_notch_not_ord 		init 65
gkcordelia_notch_not_ratio	    init 25

	opcode cordelia_notch_not, a, ak
	ain, kwet xin
kcps, krms 		pitchamdf ain, 35, 3500
kfreq_samphold = 1.5+krms*gkcordelia_notch_not_ratio

kfeedback 		= .15 + oscil3:k(.75+jitter:k(.05, 1, 3), kfreq_samphold/2)
anotch			phaser1 ain*kwet, samphold:k(kcps, metro:k(kfreq_samphold)), gkcordelia_notch_not_ord, kfeedback
anotch			= (ain / 12 - anotch) / 2

adelx				init 0
kdel_t_temp		= 1/samphold:k(kcps, metro:k(kfreq_samphold))*4
kdel_t			init 0
if kdel_t_temp > 1/32 then
	kdel_t = kdel_t_temp
endif

while kdel_t > 1.5 do
	kdel_t /= 2
od

adelx		vdelayx anotch+adelx*(1-kfeedback), a(kdel_t), 1.5, 1024
asum		sum ain*(1-kwet), anotch, adelx / 8

aout		buthp asum, 20

	xout aout
	endop

