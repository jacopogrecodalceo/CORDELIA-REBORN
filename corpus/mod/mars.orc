
; CORDELIA INIT: p1=1, 3
gScordelia_mars_paths[] fillarray   "/Users/j/Documents/PROJECTs/CORDELIA/_INSTR/sonvs/samps-joscil3/joscil3-33.wav", \
                                    "/Users/j/Documents/PROJECTs/CORDELIA/_INSTR/sonvs/samps-joscil3/joscil3-39.wav", \
                                    "/Users/j/Documents/PROJECTs/CORDELIA/_INSTR/sonvs/samps-joscil3/joscil3-45.wav", \
                                    "/Users/j/Documents/PROJECTs/CORDELIA/_INSTR/sonvs/samps-joscil3/joscil3-51.wav"
gicordelia_mars_len lenarray gScordelia_mars_paths


gicordelia_mars_win init 4096
gicordelia_mars_overlap init 2
   opcode cordelia_mars, a, aki
   ain, kmix, instances xin

ads[]       diskin gScordelia_mars_paths[instances], 1+jitter(.5, 1/64, 1/32), 0, 1
ad          = ads[0]
across      cross2 ain, ad, gicordelia_mars_win, gicordelia_mars_overlap, gihanning, .5+jitter(.5, 1, 1/32)
aharm       exciter across, 3500, 19500, 7.5+jitter(2, 1/4, 1/32), 9.5
asum        sum across, aharm*2
aout        = ain*(1-kmix)/gicordelia_mars_len + asum*kmix

if instances > 0 then
   aout += cordelia_mars(aout, kmix, instances-1)
endif

   xout aout

   endop
