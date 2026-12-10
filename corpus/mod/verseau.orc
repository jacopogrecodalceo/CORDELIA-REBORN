; CORDELIA INIT: p1=.5
gScordelia_verseau_ir       init "/Users/j/Documents/IRs/versau.wav"
gicordelia_verseau_size     init 2048
gicordelia_verseau_chs      init 2
gicordelia_verseau_ch       init 0
;gkcordelia_verseau_control  init 0

/*     instr cordelia_verseau_control
gkcordelia_verseau_control = phasor(1/9)*giCHs
    endin
    alwayson("cordelia_verseau_control")
 */
    opcode cordelia_verseau, a, ak
    ain, kwet xin

arev        pconvolve ain*kwet, gScordelia_verseau_ir, gicordelia_verseau_size, (gicordelia_verseau_ch%gicordelia_verseau_chs)+1
ain         delay ain*(1-kwet), gicordelia_verseau_size/sr, gicordelia_verseau_size/sr

aout        sum ain, arev

    xout aout
    gicordelia_verseau_ch += 1
    endop
