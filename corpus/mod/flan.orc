; CORDELIA INIT: p1=1/48, p2=.5, p3=.5

opcode cordelia_flanger, a, akkk
    ain, kdel_time, kfb, kwet xin

aout flanger ain*kwet, a(kdel_time), kfb, 10

    xout sum(ain*(1-kwet), aout)
    endop
