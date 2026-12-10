
; CORDELIA INIT: p1=.95


gicordelia_atan2s_thr = -30             ; input level (dBFS rms) above which atan2 is pushed down
gicordelia_atan2s_knee = 1.5              ; how hard (1 soft, 4 hard)
gicordelia_atan2s_tone = 5000           ; lowpass on the sharp jumps of the ramp (Hz)
gicordelia_atan2s_look = .02            ; lookahead (s): the duck is already down when the loud part arrives
gicordelia_atan2s_wout = 2              ; output gain

opcode cordelia_atan2s, a, ak
   ain, kwet xin
   are, aim hilbert ain
   aph = taninv2(aim, are) / $M_PI
   kamp rms ain, 60
   kdk = 1 / (1 + (kamp / ampdbfs(gicordelia_atan2s_thr)) ^ gicordelia_atan2s_knee)
   kdk lagud kdk, .1, .002               ; falls fast, recovers slowly
   adk interp kdk
   aenv interp kamp
   aph delay aph, gicordelia_atan2s_look                 ; signal and its envelope arrive late...
   aenv delay aenv, gicordelia_atan2s_look               ; ...so the duck is already down
   aout = aph * aenv * adk
   aout tone aout, gicordelia_atan2s_tone
   aout tone aout, gicordelia_atan2s_tone
   aout*=gicordelia_atan2s_wout
   xout aout*kwet+ain*(1-kwet)
endop

