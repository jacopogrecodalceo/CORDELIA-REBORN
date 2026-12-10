/* 
*/

gSlunek_path 	init "/Users/j/Documents/PROJECTs/CORDELIA/_INSTR/sonvs/lunefoglie.wav"
gilunek_chs		filenchnls gSlunek_path
gilunek_len		filelen gSlunek_path

gSlunek_path   init "/Users/j/Documents/PROJECTs/CORDELIA/_INSTR/sonvs/lunefoglie.wav"
gilunek_chs    filenchnls gSlunek_path
gilunek_len    filelen gSlunek_path

   instr lunek
p3 /= 4
   $CORDELIA_QUALITIEs

icps_freq   init icps
until icps_freq < 80 do
   icps_freq /= 2
od
until icps_freq >= 40 do
   icps_freq *= 2
od

idrive      init 1.5 + idyn * 2.5
ibright     init 5500 + idyn * 2500
ispread     init 1 + random(-.05, .05)          ; per-channel filter offset

iatk        init random(.5, 1) / 1000
idec1       init random(5, 15) / 1000
isus1       init random(.75, .85)
idec2       init random(120, 160) / 1000
isus2       init random(.35, .5)
irel        init random(150, 195) / 1000 * 6
            xtratim irel

aenv        = expsegr:a(.001, iatk, 1, idec1, isus1, idec2, isus2, irel, .001)

irate       = limit(icps / 440, .5, 2) * (1 + random(-.003, .003))
istart      = max(0, random(0, gilunek_len - (idur + irel) * irate))
ains[]      diskin gSlunek_path, irate, istart, 1
asrc        = ains[(ich-1) % gilunek_chs] * aenv

at          line 0, 1, 1

alow        diode_ladder asrc, (150 + random(-15, 15)) * ispread, 6, 1, 1.25

amid        butterhp asrc, 700 * ispread
amid        butterlp amid, 3000 * ispread
amid        chebyshevpoly amid, 0, -.05, -.15, .95, .25

ahigh       K35_hpf asrc, ibright * ispread, 5 + random(-1.5, 1.5), 1, 1.15

aclick      butterhp asrc, 2500
aclick      = aclick * exp(-at / .002)

ibody_dec   init .95
afreq       = icps_freq * (1 + 6 * exp(-at / .004) + exp(-at / .045))
abody       poscil3 1, afreq, gisine
abody_rel   linsegr 1, 1, 1, idyn, 0
abody       = abody * exp(-at / (ibody_dec / 6.9)) * abody_rel

asum        = alow * 1.5 + amid * .85 + ahigh * .75 + aclick * .5 + abody * idyn * .95
aout        = tanh(asum * idrive) / tanh(idrive)
aout        buthp aout, 30
aout        *= .5

   chnmix aout, sprintf("%s_%i", Sinstr_out, ich)
   endin