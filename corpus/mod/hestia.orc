; CORDELIA INIT: p1=ntof("4B"), p2=.5

    opcode cordelia_hestia_lpf, a, akk
    ain, kfreq, kq xin

kjitter_q   limit kq+jitter(kq/3, 1/32, 1/64), 1/8, 1
kcps_ladder	limit kfreq+jitter(kfreq/12, 1/32, 1/64), 15, 17500

aout		K35_lpf ain, kcps_ladder, kjitter_q*10, 1, .95

    xout aout
    endop


