/*
schmitt-trigger drone voice, after papa srapa's diy noise machines (drone voices 3 and 8)
two relaxation oscillators: a low one (square modulator, RATE x1/x10) and an audio one (PITCH, c0-e7)
switches drawn at random per note:
	0 drone · 1 fm · 2 am · 3 am+fm · 4 clean noise
white noise also feeds a sample & hold clocked at the modulator rate
*/

	instr srapa
	$CORDELIA_QUALITIEs
	$CORDELIA_RELEASE

iatk			random .002, .04
isus			= max(idur-iatk, .001)
	$CORDELIA_ENV(
		aenv cossegr 0, iatk, 1, isus, 1, irel, 0
	)

; ---- switches
imode			random 0, 4.25
imode			= int(imode)
ifm			= (imode == 1 ? 1 : 0) + (imode == 3 ? 1 : 0)
iam			= (imode == 2 ? 1 : 0) + (imode == 3 ? 1 : 0)
itonelvl		= (imode == 4 ? 0 : 1)

; ---- pots
itone			limit icps, 16.35, 2637			; PITCH + RANGE, c0 - e7
ix10			= int(random(0, 2))
irate			random .3, 9					; RATE
irate			*= ix10*9 + 1					; x1 / x10
iamt			random .15, 2.5					; FM AMOUNT (octaves)
idiv			random .1, 1					; DIVIDER
idev			= iamt*idiv
islew			random 3, 300					; rc on the modulator: low = siren slides, high = hard steps
ipwm			random .5, .7					; duty of the low oscillator
ipw				random .38, .48					; duty of the tone oscillator (asymmetric hysteresis)
inoise			random 0, .1					; NOISE
inoise			= (imode == 4 ? 1 : inoise)
ish				random 0, 1						; s&h depth on pitch (octaves)
ish				= (ish < .6 ? 0 : ish)			; mostly off

; ---- low oscillator: square, rounded by the rc
kmph			phasor irate
kmod			limit (kmph-ipwm)*1e5, -1, 1
kmod			tonek kmod, islew

; ---- noise + sample & hold
anoi			noise 1, 0
ksh				randh 1, irate

; ---- tone oscillator
kfreq			= itone * exp((kmod*idev + ksh*ish) * ifm * log(2))
kfreq			limit kfreq, 8, sr/3
asq				vco2 1, kfreq, 2, ipw

; ---- am: the modulator opens and closes the tone
kvca			= iam == 1 ? (kmod+1)/2 : 1
avca			interp kvca

aout			= asq*avca*itonelvl*.45 + anoi*inoise*.3

; ---- env out to the filter, half of the time
ienvf			= int(random(0, 2))
if ienvf == 1 then
	kcut		limit itone*2 + k(aenv)*9000, 60, 18000
	aout		tone aout, kcut					; two rc stages, stable under fast sweeps
	aout		tone aout, kcut
endif

aout			*= idyn
	$CORDELIA_OUT
	endin
