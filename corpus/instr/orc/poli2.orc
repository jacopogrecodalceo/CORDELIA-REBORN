/* 
~idi di luglio 2026
coming from another synth icreated working on cordelia reborn
è rimasto nel cuore, come argilla secca sugli scogli

ariel basis: tied notes glide (legato, the envelopes do not restart);
low dynamics are smooth and round: less drive, grit, resonance and
filter snap inside the Polivoks, softer attacks, and a gentle 24 dB
lowpass after it that opens with the dynamic
*/

	instr poli2
	$CORDELIA_QUALITIEs
	$CORDELIA_RELEASE

	itie, itiestatus	tie_status

; once per phrase (skipped when tied): your envelope, and the Polivoks
; below, keep running through the tie instead of restarting
tigoto SKIP_I
	$CORDELIA_ENV(
		aenv cossegr 0, .005, 1, idur/2, .5, (idur/2)-.005, .35, irel, 0
	)
	idyn_last	init idyn
	icps_last	init icps
SKIP_I:

	igl		= idur;min(.09, idur/3) ; glide time, set to idur for full-length glissandi

	if itiestatus == -1 || itiestatus == 0 then
		adyn_line	init idyn
		kcps_line	init icps
	else
		adyn_line	cosseg idyn_last, igl, idyn
		kcps_line	cosseg icps_last, igl, icps
	endif

	idyn_last	= idyn
	icps_last	= icps

	kdyn		= k(adyn_line)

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
; ---- vcf: soft playing = less snap, drive and grit (round), loud = as before
kenv_amount = 1.5 + 2 * kdyn          ; octaves (3.5 at full dynamic)
kkbd_track = 0.5
kdrive = 1 + kdyn                     ; 2 at full dynamic
kslew_grit = .4 + .8 * kdyn           ; 1.2 at full dynamic
; ---- vcf envelope: a slower, rounder opening when soft
kvcf_a = 0.002 + .02 * (1 - kdyn)
kvcf_d = 0.18
kvcf_s = 0.1
kvcf_r = 0.1
kvcf_cycle = 0
; ---- vca envelope: a softer attack when soft
kvca_a = 0.002 + .012 * (1 - kdyn)
kvca_d = 0.3
kvca_s = 0.7
kvca_r = 0.08
kvca_cycle = 0

; the gate stays open through a tied phrase, it closes at its end
kgate init 1
if release() == 1 then
	kgate = 0
endif
; cutoff and resonance: as before, but a curve, so soft notes stay dark
kcutoff = 300 + kdyn ^ 1.5 * 11500
kres = kdyn ^ 1.5
kmode init 0
a_ext = 0

; the Polivoks and the filters keep their state on ties (no restart, no click)
tigoto SKIP_P
aout polivoks a_ext,
	kcps_line, kgate, kgain, kglide, kvolume, kdrift,
	klfo_rate, klfo_shape, klfo_to_vco, klfo_to_vcf, klfo_to_vca,
	kvco_1_range, kvco_1_wave,
	kvco_2_range, kvco_2_wave, kvco_2_tune,
	kmix_vco_1, kmix_vco_2, kmix_noise, kmix_ext,
	kcutoff, kres, kmode, kenv_amount, kkbd_track, kdrive, kslew_grit,
	kvcf_a, kvcf_d, kvcf_s, kvcf_r, kvcf_cycle,
	kvca_a, kvca_d, kvca_s, kvca_r, kvca_cycle

; roundness: a gentle 24 dB lowpass that follows the pitch and opens with
; the dynamic (about 1 kHz on a soft A3, fully open at ff)
kpost = limit(kcps_line * (2 + 14 * kdyn ^ 1.5) + 400 + 17000 * kdyn ^ 2, 200, 18000)
aout butlp aout, kpost
aout butlp aout, kpost
SKIP_P:

;aout /= 4
	$CORDELIA_OUT
	endin