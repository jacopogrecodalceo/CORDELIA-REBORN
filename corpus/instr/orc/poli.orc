/* 
~idi di luglio 2026
coming from another synth icreated working on cordelia reborn
è rimasto nel cuore, come argilla secca sugli scogli
*/

	instr poli
	$CORDELIA_QUALITIEs
	$CORDELIA_RELEASE
	$CORDELIA_ENV(
		aenv cossegr 0, .005, 1, idur/2, .5, (idur/2)-.005, .35, irel, 0
	)

kgain = 1
kglide = 0.02
kvolume = 0.6
kdrift = 0.06
; ---- modulator (lfo)
klfo_rate = 5
klfo_shape = 0        ; 0 tri, 1 square, 2 random, 3 noise
klfo_to_vco = 0       ; semitones
klfo_to_vcf = 0.3     ; octaves
klfo_to_vca = 0
; ---- vco 1 / vco 2
kvco_1_range = 1      ; 0=32' 1=16' 2=8' 3=4' 4=2'
kvco_1_wave = 1       ; 0 tri, 1 saw, 2 square, 3 pulse 1, 4 pulse 2
kvco_2_range = 1
kvco_2_wave = 3
kvco_2_tune = 0.1     ; semitones
; ---- mixer
kmix_vco_1 = 0.8
kmix_vco_2 = 0.6
kmix_noise = 0
kmix_ext = 0
; ---- vcf
kenv_amount = 3.5     ; octaves
kkbd_track = 0.5
kdrive = 2
kslew_grit = 1.2
; ---- vcf envelope
kvcf_a = 0.002
kvcf_d = 0.18
kvcf_s = 0.1
kvcf_r = 0.1
kvcf_cycle = 0
; ---- vca envelope
kvca_a = 0.002
kvca_d = 0.3
kvca_s = 0.7
kvca_r = 0.08
kvca_cycle = 0

kgate init 1
if release() == 1 then
	kgate = 0
endif
kcutoff = 300+idyn*11500
kres = idyn
kmode init 0
a_ext = 0
aout polivoks a_ext,
	icps, kgate, kgain, kglide, kvolume, kdrift,
	klfo_rate, klfo_shape, klfo_to_vco, klfo_to_vcf, klfo_to_vca,
	kvco_1_range, kvco_1_wave,
	kvco_2_range, kvco_2_wave, kvco_2_tune,
	kmix_vco_1, kmix_vco_2, kmix_noise, kmix_ext,
	kcutoff, kres, kmode, kenv_amount, kkbd_track, kdrive, kslew_grit,
	kvcf_a, kvcf_d, kvcf_s, kvcf_r, kvcf_cycle,
	kvca_a, kvca_d, kvca_s, kvca_r, kvca_cycle
aout /= 4
	$CORDELIA_OUT
	endin
