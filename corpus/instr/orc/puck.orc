	instr puck
	$CORDELIA_QUALITIEs
	$CORDELIA_RELEASE
	$CORDELIA_ENV(
		aenv cossegr 1, idur, .75, irel, 0
	)

ipanfreq	random -.25, .25

ifn		init 0
imeth		init 6

iharm		init (ich%2)+1

aout		pluck idyn, (icps*iharm) + randomi:k(-ipanfreq, ipanfreq, 1/idur), icps, ifn, imeth

	$CORDELIA_OUT
	endin
