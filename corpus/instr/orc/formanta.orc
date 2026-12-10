; N.B. Path without the last slash / !!!
#define formanta_path 			#"/Users/j/Documents/PROJECTs/CORDELIA/_INSTR/sonvs/samps-formanta"#
giformanta_tuning init 1

	instr formanta
$CORDELIA_QUALITIEs
$CORDELIA_RELEASE
$CORDELIA_ENV(
	aenv cossegr 1, idur, .95, irel, 0
)

inote = 69 + 12 * log2(icps / A4)
if inote <= 17 && inote > 0 then
        irootnote = 12
        Sbase_name init "12-F-1.wav"
elseif inote <= 18 && inote > 17 then
        irootnote = 18
        Sbase_name init "18-F#-1.wav"
elseif inote <= 19 && inote > 18 then
        irootnote = 19
        Sbase_name init "19-G-1.wav"
elseif inote <= 20 && inote > 19 then
        irootnote = 20
        Sbase_name init "20-G#-1.wav"
elseif inote <= 21 && inote > 20 then
        irootnote = 21
        Sbase_name init "21-A-1.wav"
elseif inote <= 22 && inote > 21 then
        irootnote = 22
        Sbase_name init "22-A#-1.wav"
elseif inote <= 23 && inote > 22 then
        irootnote = 23
        Sbase_name init "23-B-1.wav"
elseif inote <= 24 && inote > 23 then
        irootnote = 24
        Sbase_name init "24-C0.wav"
elseif inote <= 25 && inote > 24 then
        irootnote = 25
        Sbase_name init "25-C#0.wav"
elseif inote <= 26 && inote > 25 then
        irootnote = 26
        Sbase_name init "26-D0.wav"
elseif inote <= 27 && inote > 26 then
        irootnote = 27
        Sbase_name init "27-D#0.wav"
elseif inote <= 28 && inote > 27 then
        irootnote = 28
        Sbase_name init "28-E0.wav"
elseif inote <= 29 && inote > 28 then
        irootnote = 29
        Sbase_name init "29-F0.wav"
elseif inote <= 30 && inote > 29 then
        irootnote = 30
        Sbase_name init "30-F#0.wav"
elseif inote <= 31 && inote > 30 then
        irootnote = 31
        Sbase_name init "31-G0.wav"
elseif inote <= 32 && inote > 31 then
        irootnote = 32
        Sbase_name init "32-G#0.wav"
elseif inote <= 33 && inote > 32 then
        irootnote = 33
        Sbase_name init "33-A0.wav"
elseif inote <= 34 && inote > 33 then
        irootnote = 34
        Sbase_name init "34-A#0.wav"
elseif inote <= 35 && inote > 34 then
        irootnote = 35
        Sbase_name init "35-B0.wav"
elseif inote <= 36 && inote > 35 then
        irootnote = 36
        Sbase_name init "36-C1.wav"
elseif inote <= 37 && inote > 36 then
        irootnote = 37
        Sbase_name init "37-C#1.wav"
elseif inote <= 38 && inote > 37 then
        irootnote = 38
        Sbase_name init "38-D1.wav"
elseif inote <= 39 && inote > 38 then
        irootnote = 39
        Sbase_name init "39-D#1.wav"
elseif inote <= 40 && inote > 39 then
        irootnote = 40
        Sbase_name init "40-E1.wav"
elseif inote <= 41 && inote > 40 then
        irootnote = 41
        Sbase_name init "41-F1.wav"
elseif inote <= 42 && inote > 41 then
        irootnote = 42
        Sbase_name init "42-F#1.wav"
elseif inote <= 43 && inote > 42 then
        irootnote = 43
        Sbase_name init "43-G1.wav"
elseif inote <= 44 && inote > 43 then
        irootnote = 44
        Sbase_name init "44-G#1.wav"
elseif inote <= 45 && inote > 44 then
        irootnote = 45
        Sbase_name init "45-A1.wav"
elseif inote <= 46 && inote > 45 then
        irootnote = 46
        Sbase_name init "46-A#1.wav"
elseif inote <= 47 && inote > 46 then
        irootnote = 47
        Sbase_name init "47-B1.wav"
elseif inote <= 48 && inote > 47 then
        irootnote = 48
        Sbase_name init "48-C2.wav"
elseif inote <= 49 && inote > 48 then
        irootnote = 49
        Sbase_name init "49-C#2.wav"
elseif inote <= 50 && inote > 49 then
        irootnote = 50
        Sbase_name init "50-D2.wav"
elseif inote <= 51 && inote > 50 then
        irootnote = 51
        Sbase_name init "51-D#2.wav"
elseif inote <= 52 && inote > 51 then
        irootnote = 52
        Sbase_name init "52-E2.wav"
elseif inote <= 53 && inote > 52 then
        irootnote = 53
        Sbase_name init "53-F2.wav"
elseif inote <= 54 && inote > 53 then
        irootnote = 54
        Sbase_name init "54-F#2.wav"
elseif inote <= 55 && inote > 54 then
        irootnote = 55
        Sbase_name init "55-G2.wav"
elseif inote <= 56 && inote > 55 then
        irootnote = 56
        Sbase_name init "56-G#2.wav"
elseif inote <= 57 && inote > 56 then
        irootnote = 57
        Sbase_name init "57-A2.wav"
elseif inote <= 58 && inote > 57 then
        irootnote = 58
        Sbase_name init "58-A#2.wav"
elseif inote <= 59 && inote > 58 then
        irootnote = 59
        Sbase_name init "59-B2.wav"
elseif inote <= 60 && inote > 59 then
        irootnote = 60
        Sbase_name init "60-C3.wav"
elseif inote <= 61 && inote > 60 then
        irootnote = 61
        Sbase_name init "61-C#3.wav"
elseif inote <= 62 && inote > 61 then
        irootnote = 62
        Sbase_name init "62-D3.wav"
elseif inote <= 63 && inote > 62 then
        irootnote = 63
        Sbase_name init "63-D#3.wav"
elseif inote <= 64 && inote > 63 then
        irootnote = 64
        Sbase_name init "64-E3.wav"
elseif inote <= 65 && inote > 64 then
        irootnote = 65
        Sbase_name init "65-F3.wav"
elseif inote <= 66 && inote > 65 then
        irootnote = 66
        Sbase_name init "66-F#3.wav"
elseif inote <= 67 && inote > 66 then
        irootnote = 67
        Sbase_name init "67-G3.wav"
elseif inote <= 68 && inote > 67 then
        irootnote = 68
        Sbase_name init "68-G#3.wav"
elseif inote <= 69 && inote > 68 then
        irootnote = 69
        Sbase_name init "69-A3.wav"
elseif inote <= 70 && inote > 69 then
        irootnote = 70
        Sbase_name init "70-A#3.wav"
elseif inote <= 71 && inote > 70 then
        irootnote = 71
        Sbase_name init "71-B3.wav"
elseif inote <= 72 && inote > 71 then
        irootnote = 72
        Sbase_name init "72-C4.wav"
elseif inote <= 73 && inote > 72 then
        irootnote = 73
        Sbase_name init "73-C#4.wav"
elseif inote <= 74 && inote > 73 then
        irootnote = 74
        Sbase_name init "74-D4.wav"
elseif inote <= 75 && inote > 74 then
        irootnote = 75
        Sbase_name init "75-D#4.wav"
elseif inote <= 76 && inote > 75 then
        irootnote = 76
        Sbase_name init "76-E4.wav"
elseif inote <= 77 && inote > 76 then
        irootnote = 77
        Sbase_name init "77-F4.wav"
elseif inote <= 78 && inote > 77 then
        irootnote = 78
        Sbase_name init "78-F#4.wav"
elseif inote <= 79 && inote > 78 then
        irootnote = 79
        Sbase_name init "79-G4.wav"
elseif inote <= 80 && inote > 79 then
        irootnote = 80
        Sbase_name init "80-G#4.wav"
elseif inote <= 81 && inote > 80 then
        irootnote = 81
        Sbase_name init "81-A4.wav"
elseif inote <= 82 && inote > 81 then
        irootnote = 82
        Sbase_name init "82-A#4.wav"
elseif inote <= 83 && inote > 82 then
        irootnote = 83
        Sbase_name init "83-B4.wav"
elseif inote <= 84 && inote > 83 then
        irootnote = 84
        Sbase_name init "84-C5.wav"
elseif inote <= 85 && inote > 84 then
        irootnote = 85
        Sbase_name init "85-C#5.wav"
elseif inote <= 86 && inote > 85 then
        irootnote = 86
        Sbase_name init "86-D5.wav"
elseif inote <= 87 && inote > 86 then
        irootnote = 87
        Sbase_name init "87-D#5.wav"
elseif inote <= 88 && inote > 87 then
        irootnote = 88
        Sbase_name init "88-E5.wav"
elseif inote <= 89 && inote > 88 then
        irootnote = 89
        Sbase_name init "89-F5.wav"
elseif inote <= 90 && inote > 89 then
        irootnote = 90
        Sbase_name init "90-F#5.wav"
elseif inote <= 91 && inote > 90 then
        irootnote = 91
        Sbase_name init "91-G5.wav"
elseif inote <= 92 && inote > 91 then
        irootnote = 92
        Sbase_name init "92-G#5.wav"
elseif inote <= 93 && inote > 92 then
        irootnote = 93
        Sbase_name init "93-A5.wav"
elseif inote <= 94 && inote > 93 then
        irootnote = 94
        Sbase_name init "94-A#5.wav"
elseif inote <= 95 && inote > 94 then
        irootnote = 95
        Sbase_name init "95-B5.wav"
elseif inote <= 96 && inote > 95 then
        irootnote = 96
        Sbase_name init "96-C6.wav"
elseif inote <= 97 && inote > 96 then
        irootnote = 97
        Sbase_name init "97-C#6.wav"
elseif inote <= 98 && inote > 97 then
        irootnote = 98
        Sbase_name init "98-D6.wav"
elseif inote <= 99 && inote > 98 then
        irootnote = 99
        Sbase_name init "99-D#6.wav"
elseif inote <= 127 && inote > 99 then
        irootnote = 101
        Sbase_name init "100-E6.wav"
endif

irootnote2cps = A4 * pow(2, (inote - 69) / 12)
iratio = icps*giformanta_tuning / irootnote2cps

Spath sprintf "%s/%s", $formanta_path, Sbase_name
;prints sprintf("%s\n", Spath )

ain	diskin Spath, iratio;, random:i(0, .005)

; ADD A CODA (generally samps are short)
ilen 	init filelen(Spath)/iratio
acoda init 0
if idur > ilen then
/* 		kgrain_freq			init	8
	kgrain_pitch		init	iratio
	kgrain_size			init	16/ilen
	kgrain_pointrate	linseg	1, idur, 0
	igrain_fn			init	gihanning
	igrain_overlaps		init	32/ilen
	igrain_maxsize		init	ilen
	igrain_offset		init	0
	acoda				diskgrain Spath, 1, kgrain_freq, kgrain_pitch, kgrain_size, kgrain_pointrate, igrain_fn, igrain_overlaps, igrain_maxsize , igrain_offset
*/

	iolaps  		init 8
	igr_size 	init ilen/4
	igr_freq		init iolaps/igr_size
	ips     		init 1/iolaps

	istr 			init 1/idur ;linseg 1/idur, idur, (1/64)/idur  ; timescale
	ipitch 		init iratio  ; pitchscale

	acoda			diskgrain Spath, 1, igr_freq*(1+oscili:k(1, gkBEATf*4)), ipitch, igr_size, -ips*istr, gihanning, iolaps

	;acoda		reverb agrain/2, idur-random:i(0, .005);, ilen*4 
	;acoda		valpass ain/2, idur-random:i(0, .005), ilen/100, idur
	acoda		*= linseg(0, ilen-ilen/4, .35, ilen/4, 1, ilen/4, .5, idur-ilen-(ilen/4)-ilen/4, .15)

endif

aout		= ain + acoda

aout 		diode_ladder aout, limit(20$k-((1-idyn)*(18.5$k+jitter(1000, 1/8, 1/32))), 20, 20$k), random:i(1/9, 1/3)*10, 1, 1.15

	$CORDELIA_OUT
	endin


