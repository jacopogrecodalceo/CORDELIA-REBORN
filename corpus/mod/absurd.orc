; CORDELIA INIT: p1=i(gkBEATf), p2=.5

    opcode cordelia_absurd_dist, a, akk
    ain, kp, kwet xin
    setksmps 1

abal    balance2 abs(ain), ain
amod	abs lfo:a(1, kp/2)

abal    *= (1-amod)
ain     *= amod

asum	sum abal, ain
asum    buthp asum, 20

aout    sum ain*(1-kwet), asum*kwet

    xout aout
    endop
