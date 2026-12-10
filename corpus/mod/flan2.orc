; CORDELIA INIT: p1=1/24, p2=.5, p3=.5, 4

opcode cordelia_flanger2, a, akkki
    ain, kdel_time, kfb, kwet, instances xin

aout	flanger ain*kwet, a(kdel_time), kfb, 10

if instances > 1 then
    aout += cordelia_flanger2(aout*kwet, kdel_time*instances + random:i(-1/12, 1/12), kfb, instances-1)/instances
endif

    xout sum(ain*(1-kwet), aout)
    
    endop
