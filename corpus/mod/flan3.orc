; CORDELIA INIT: p1=1/24, p2=.5, p3=.5

gicordelia_flanger3_maxfb	init .995

opcode cordelia_flanger3, a, akkk
    ain, kdel_time, kfb, kwet xin

kdel    = kdel_time

a1		flanger (ain*kwet)/3, a(kdel), portk(kfb%gicordelia_flanger3_maxfb, .015), 10

kdel	*= 2
kfb		*= 2
a2		flanger (ain*kwet)/3, a(kdel), portk(kfb%gicordelia_flanger3_maxfb, .015), 10

kdel	*= 3
kfb		*= 3
a3		flanger (ain*kwet)/3, a(kdel), portk(kfb%gicordelia_flanger3_maxfb, .015), 10

aout sum a1, a2, a3

    xout sum(ain*(1-kwet), aout)
    
    endop
