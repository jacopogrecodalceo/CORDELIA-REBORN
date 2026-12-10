; CORDELIA INIT: p1=1

gkcordelia_alasp_control_flag init 0
gkcordelia_alasp_possibilities init 1
   instr cordelia_alasp_control
gkcordelia_alasp_control_flag     floor randomh:k(0, 2, 1/4+gkcordelia_alasp_possibilities/4, 2, 2)
gkcordelia_alasp_control_flag     limit gkcordelia_alasp_control_flag, 0, 1
   endin
   alwayson("cordelia_alasp_control")

gicordelia_alasp_ord_mov_1[] fillarray -2, 3, 5
gicordelia_alasp_ord_mov_2[] fillarray 7, -5, 6
gicordelia_alasp_ord_mov_3[] fillarray 10, 8, 12

gicordelia_alasp_size   init 16384
gicordelia_alasp_ord	   init 512
gkcordelia_alasp_prd	   init 64

	opcode cordelia_alasp, a, ak
	ain, kwet xin

/*
kflg -- compute flag, non-zero values switch on linear prediction analysis replacing filter coefficients, zero switch it off, keeping current filter coefficients.
kprd -- analysis period in samples, determining how often new coefficients are computed.
isiz -- size of lpc input frame in samples.
iord -- linear predictor order.
*/
gkcordelia_alasp_possibilities     = 1-follow2(ain, .005, .125)
/*
from rpr ancient wisdom:
kcfs[], krms, kerr, kf lpcanal kread, 1, ich, gicordelia_alasp_size, iord, gihanning
*/
kcfs[], krms, kerr, kf lpcanal ain, gkcordelia_alasp_control_flag, gkcordelia_alasp_prd+random:i(-12, 12), gicordelia_alasp_size, gicordelia_alasp_ord

;kf       portk kf/2, 1.5+jitter(.5, 1, 1/32)
kf       samphold kf, metro(1)

ckgoto (kf <= 10), BYPASS

while kf < 96 do
   kf *= 2
od
while kf > ntof("5B") do
   kf /= 2
od

kn_harm = sr/kf

if changed2(kf) == 1 then
   kis_port floor randomh:k(-4, 2, 1/2, 3)
   kis_port limit kis_port, 0, 1
endif

kf       portk kf, (.5+jitter(.5, 1/4, 1/12))*kis_port

as1      vco2 1/4, kf
as2      vco2 1/4+jitter(1/4, 1, 1/12), portk(kf*cent(gicordelia_alasp_ord_mov_1[randomh:k(0, lenarray(gicordelia_alasp_ord_mov_1), 1/3, 3)]*100), (.5+jitter(.5, 1/4, 1/12))*(1-krms*kerr))
as3      vco2 1/4+jitter(1/4, 1, 1/12), portk(kf*cent(gicordelia_alasp_ord_mov_2[randomh:k(0, lenarray(gicordelia_alasp_ord_mov_2), 1/4, 3)]*100), (.5+jitter(.5, 1/4, 1/12))*(1-krms*kerr))
as4      vco2 1/4+jitter(1/4, 1, 1/12), portk(kf*cent(gicordelia_alasp_ord_mov_3[randomh:k(0, lenarray(gicordelia_alasp_ord_mov_3), 1/5, 3)]*100), (.5+jitter(.5, 1/4, 1/12))*(1-krms*kerr))

;anoi fractalnoise 1/32, 1+jitter(1, 1/8, 1/32)
anoi           dust2 1/2*portk((kf > 0 ? 1 : 0), .005), 512+jitter(256, 1, 1/8)

asource        sum as1, as2, as3, as4, anoi
alpc		      allpole asource*krms*kerr*(4-(kwet))/12, kcfs
aex            exciter alpc, 3500, 19500, 7.5+jitter(2.5, 1/8, 1/32), 9.5

aout           sum alpc, aex*12

ain		      delay ain, gicordelia_alasp_size/sr, gicordelia_alasp_size/sr
aout		      = ain*(1-kwet) + aout*kwet

	xout aout / 2

BYPASS:

	endop
