giedo12					ftgen 0, 0, 0, -2, 12, 2/1, A4, 69, 1, 1.0594630943592953, 1.122462048309373, 1.189207115002721, 1.2599210498948732, 1.3348398541700344, 1.4142135623730951, 1.4983070768766815, 1.5874010519681994, 1.681792830507429, 1.7817974362806785, 1.8877486253633868, 2/1

gkswing	init 0

gktuning init giedo12
gktuning_len init tab_i(0, i(gktuning))
gScsound_score init ""

gSmouth[]		init ginchnls

indx		init 0
until	indx == ginchnls do
	gSmouth[indx]		sprintf	"mouth_%i", indx+1
	indx	+= 1
od

gkabstime	init 0 
gkdiv		init 64 ;max division of main tempo for heart and lungs

;	HEART
;	tempo for heart
giPULSE_AT_INIT init 60
gkpulse 		init giPULSE_AT_INIT
gkBEATf		init giPULSE_AT_INIT / 60
gkBEATs		init 1 / (giPULSE_AT_INIT / 60)

	instr heart

if gkpulse <= 0 then
	gkpulse = gizero
endif

gkBEATf		= gkpulse / 60				;frequency for a quarter note in Hz
gkBEATs		= 1 / (gkpulse / 60)		;time of a quarter note in sec
gkBEATms	= gkBEATs*1000

kph		init 0
kph		phasor (gkpulse / gkdiv) / 60

aph		init 0
aph		phasor (gkpulse / gkdiv) / 60

gkBEATn		init 0				;number of beats from the beginning of session
klast_n		init -1

if (((kph*gkdiv)%1) < klast_n) then
	gkBEATn += 1
endif

klast_n	= ((kph*gkdiv)%1)

gkBEATc	init 0				;number of beats from the beginning of session
klast_c	init -1

if kph < klast_c then
	gkBEATc += 1
endif

klast_c	= kph

/* kswing = (kph*gkdiv)%1
if gkswing > 0 && kswing > .5 then
	kph = (.5 + (kph - .5) * (1 - gkswing))%1
	aph = (.5 + (aph - .5) * (1 - gkswing))%1
endif */

	chnset	kph, "heart"
	chnset	aph, "heart_a"


gkabstime	times

if changed2(gktuning) == 1 then
	schedulek "tuning_info", 0, 1
endif

schedule "heartbeat_print", 0, 0

	endin
;	alwayson("heart")

	instr tuning_info
gktuning_len	tab 0, i(gktuning)
	turnoff
	endin

gkheartbeat_print_fact init 1

	instr heartbeat_print_control

if	gkpulse < 40 then
	gkheartbeat_print_fact = 32 
elseif	gkpulse > 40 && gkpulse < 160 then
	gkheartbeat_print_fact = 16
else
	gkheartbeat_print_fact = 8
endif

kph	chnget "heart"	
kph	= (kph * gkheartbeat_print_fact)
kph	= kph % 1

klast init -1

schedule "heartbeat_print", .125, 1

if (kph < klast) then
	schedulek "heartbeat_print", 0, 1
endif

klast	= kph

	endin
	alwayson("heartbeat_print_control")

	instr heartbeat_print
gipulse_AT_INIT = i(gkpulse)
gibeats = i(gkBEATs)
gibeatms = i(gkBEATms)
gibeatf = i(gkBEATf)
gibeatn = i(gkBEATn)
prints("heartbeat 🦄 ")
prints("· ")
prints("%04i ", gibeatn)
prints("· ")
prints("BPM: %.02f", gipulse_AT_INIT)
prints("· ")
prints("BEATS: %.02fs", gibeats)
prints("· ")
prints("FREQ: %.02fHz", gibeatf)
prints("\n")
turnoff
	endin


/* 
	instr cordelia_serial_handler
; Open serial port (e.g., "/dev/ttyUSB0" on Linux, "COM3" on Windows)
gicordelia_serial_handle serialBegin "/dev/cu.usbmodemornament_crime1", gicordelia_serial_baudrate

if gicordelia_serial_handle < 0 then
	prints "Serial port failed to open\n"
	turnoff
endif

prints "Serial port opened\n"
	endin
	schedule "cordelia_serial_handler", 0, -1
 */

/*
;	LINK
;	heart is master, Link follows gkpulse
gilinkpeer		link_create giPULSE_AT_INIT
gilinkquant		init 4 ; beats per bar, same as Ableton's quantum
gilinklat		init 0 ; Cordelia output latency in sec, measure and set

	instr link

link_enable gilinkpeer, 1

kph		chnget "heart"
klbeat, klphase, kltime		link_beat_get gilinkpeer, gilinkquant

kpulse	= gkpulse

if kpulse >= 10 then

	if timeinstk() == 1 || changed2(kpulse) == 1 then
		link_tempo_set gilinkpeer, kpulse
		kheart	= (gkBEATc + kph) * gkdiv		;heart position in beats
		link_beat_force gilinkpeer, kheart, kltime + gilinklat, gilinkquant
		;printks "link 🔗 · BPM: %.02f · peers: %i\n", 0, kpulse, link_peers(gilinkpeer)
	endif

	ktempo link_tempo_get gilinkpeer
	if abs(ktempo - kpulse) > 1/8 then
		link_tempo_set gilinkpeer, kpulse
	endif

endif

	endin
	alwayson("link")

*/

;	LINK
;	heart is master, Link follows gkpulse
gilinkpeer		link_create giPULSE_AT_INIT
gilinkquant		init 4 ; beats per bar, same as Ableton's quantum
gilinklat		init 0 ; Cordelia output latency in sec, measure and set

	instr link

link_enable gilinkpeer, 1

kph		chnget "heart"
klbeat, klphase, kltime		link_beat_get gilinkpeer, gilinkquant

kpulse	= gkpulse

;	heart runs on the audio card's clock, Link on the computer's clock: they drift apart.
;	So Link is compared with heart all the time and moved back onto it.
ksum	init 0
kcnt	init 0
kfar	init 0
ktog	init 0
ktset	init i(gkpulse)
kzero	init 0

if kpulse >= 10 then

	;	link_tempo_set ignores a value equal to its last one: 1e-9 on / off, so a tempo changed by another peer is put back
	ktempo link_tempo_get gilinkpeer
	if abs(ktempo - kpulse) > .0001 * kpulse then
		ktog	= 1 - ktog
		ktset	= kpulse + ktog * 1e-9
		link_tempo_set gilinkpeer, ktset
	endif

	;	heart minus Link, in beats, within half a bar
	kheart	= (gkBEATc + kph) * gkdiv		;heart position in beats
	kerr	= kheart - (klbeat + gilinklat * kpulse / 60)
	kerr	= kerr - gilinkquant * round(kerr / gilinkquant)

	kfar	= (abs(kerr) > .25 ? kfar + 1 : 0)
	ksum	+= kerr
	kcnt	+= 1

	kforce	= 0
	kcorr	= 0
	if timeinstk() == 1 || kfar > .25 * kr then
		;	start, or far away for 1/4 s (joined another session, wifi lost): align at once
		kforce	= 1
		kcorr	= kerr
	elseif kcnt >= 4 * kr then
		;	every 4 s: the average error (one reading jitters by the audio buffer), corrected above 1/2 ms
		kcorr	= ksum / kcnt
		kforce	= (abs(kcorr) * 60 / kpulse > .0005 && kfar == 0 ? 1 : 0)
		ksum	= 0
		kcnt	= 0
	endif

	if kforce == 1 then
		;	link_beat_force applies the beat of its PREVIOUS call (bug in the opcode): so always beat 0,
		;	at the time of heart's last bar line
		kbar	= (klbeat + kcorr) / gilinkquant
		kbar	= (kbar - floor(kbar)) * gilinkquant
		kzero	= kltime - kbar * 60 / kpulse
		link_beat_force gilinkpeer, 0, kzero, gilinkquant
		ksum	= 0
		kcnt	= 0
		kfar	= 0
	endif

else
	ksum	= 0
	kcnt	= 0
	kfar	= 0
endif

	endin
	alwayson("link")

