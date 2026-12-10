#let main_color = rgb("#3d3d3d")
#let color1 = rgb("#9934ff")

#show link: it => underline(it)
#show "∙": text(size: .75em)[·]
#show "Cordelia": text(style: "italic")[Cordelia]

#set text(
	size: 11pt,
	font: "Junicode",
	fill: main_color
)

#set par(justify: true)

// quotation marks: « » for double, ‹ › for single
#set smartquote(quotes: (double: ("«", "»"), single: ("‹", "›")))

// short quotes inside the text, in italics
#show quote.where(block: false): set text(style: "italic")

// long quotes on their own, smaller
#show quote.where(block: true): set text(size: 9pt)

// narrative citation: "Author (year)"
#let citep(key) = cite(key, form: "prose")

#let META = (
	title: "Cordelia, or the utopia of a method",
	subtitle: "writing music and movement with a personal live coding environment",
	author: "Jacopo Greco d'Alceo",
	year: 2026,
)

#set document(title: META.title, author: META.author)

#stack(
	spacing: 10pt,
	text(size: 21pt, weight: "bold", META.title),
	text(size: 13pt, style: "italic", META.subtitle),
	text(size: 11pt)[#META.author #h(.5em)],
	line(length: 50%, stroke: .5pt + main_color),
)

= Description of the research project

== Subject

This project investigates what happens when a composer builds a radically personal environment instead of relying on universal tools: how such a tool shapes a composer's knowledge, aesthetics and style; whether a highly organised environment can remain poetic and adaptable; and whether a deliberately biased tool can still carry its vision to others.

These objectives are studied through Cordelia#footnote[Cordelia consists of a text-based language compiled in Python with the Csound audio engine, together with tools for notation (LilyPond). The grammar rests on an isorhythmic principle: each musical parameter is written as a cycle (_talea_) read at its own rate, so the same syntax serves both written composition and live performance. Repositories: #link("https://github.com/jacopogrecodalceo/CORDELIA")[github.com/jacopogrecodalceo/CORDELIA] and #link("https://github.com/jacopogrecodalceo/CORDELIA-REBORN")[github.com/jacopogrecodalceo/CORDELIA-REBORN].], an open-source environment for composition and live coding that I have developed since 2023, and through two new works: a solo and a choreographic piece created with the dancer Mélisande Tonolo and with dance students of the Royal Conservatoire Antwerp.

== Theoretical and artistic framework

Most music technology is designed to serve everyone and tends towards standardisation#footnote[This was not always the case. In the electronic studios of the 1950s, such as the WDR in Cologne or the GRM in Paris, composers and engineers built tools for the works they were making. At the Institute of Sonology, Gottfried Michael Koenig developed composition programs such as PROJECT 1 and PROJECT 2, which #quote(block: false, attribution: [@koenig1970])[any composer can use just as he uses manuscript paper] @koenig1970.]. A growing number of composers make the opposite choice: they build their own tools, and with them their own method. Live coding, the practice of writing and modifying code in real time in front of an audience, is one of the places where this choice is most visible. Since the early 2000s it has developed both as an artistic practice and as a field of research @toplap2004, which has studied the programming language as a musical instrument @blackwell2005, code as a form of musical score @magnusson2011 @magnusson2019 and live coding as a practice shared across music, dance and the visual arts @blackwell2022.

A second body of research concerns instruments designed by and for their makers. #citep(<schnell2002>) describe #quote(block: false, attribution: [@schnell2002])[composed instruments], whose design is already part of the composition. #citep(<magnusson2009>) argues that digital instruments are epistemic tools, carrying the theory and aesthetic choices of those who build them. Verrando's #quote(block: false, attribution: [@verrando2012])[nuova liuteria] @verrando2012 treats instrument-making as a phase of the compositional act and of the search for a personal sound @verrando2021. #citep(<stiegler2018>) gives a reason why this matters: the tool is #quote(block: false, attribution: [@stiegler2018])[above all memory], an #quote(block: false, attribution: [@stiegler2018])[already there] carrying a past its user has not lived; it works as a grammar that regulates language, and therefore the artistic outcome. A personal environment makes this memory explicit, since #quote(block: false, attribution: [@stiegler2018])[the possibilities of the what are constitutive of the very possibility of the who]: the instruments and techniques composers inherit constitute the space in which they can exist and express themselves. \
Does an environment that includes the instrument, the performance and the notation already store the compositional decisions of its author, and pass them on to every work made with it?

The search for a personal instrument often comes from or leads to the exploration of other disciplines. Harry Partch's self-built instruments led him towards what he calls a "corporeal" music, in which sound, body, gesture and stage became inseparable @partch1974. #citep(<lehmann2012>) describes this opening as "relational music", defined by its links with images, actions, movements and words. What this process renews is the act and the very concept of composing, understood, after Simondon, as a continuous process of individuation rather than a fixed form @simondon2005. In the work of Aperghis, Kagel, Schnebel and Stockhausen, and more recently Thierry De Mey and Jeppe Ernst, movement becomes a field of musical composition. Electroacoustic music, by contrast, has long separated sound from the physical gesture that produces it @emmerson2007. In this research, as in my work#footnote[The integration of choreography is also a way to move beyond, aesthetically and ethically, the frameworks that Simondon criticises: hylomorphism, the rigid opposition between form and matter, and substantialism, the notion that the individual is a pre-existing substance rather than a process @simondon2005.], I explore choreographic movement in two ways: inside the code, in the definitions of the language, and outside it, in the body. Live coding has been applied to choreography @sicchio2014, usually with sound made by other artists, while interactive systems connect dance and music by treating the body as data. In both cases, the composer's language itself remains unchanged by dance. I propose to develop within Cordelia a language that speaks to choreography both through its definitions and through its sonic result.

== State of the art and situating the project

Two families of tools dominate the field. Performance-first languages such as TidalCycles @mclean2010, Sonic Pi @aaron2013 or Sardine @forment2023 favour immediacy and pattern. Notation-centred systems such as OpenMusic @assayag1999 or the bach library for Max @agostini2015 favour precision and the written score. Projects such as FluCoMa have shown how tools built for composers can be documented and shared with an artistic community @tremblay2022. Few environments combine composition, live coding and notation in one place, and those that try are designed as general tools for a broad community.

Between music and dance, one shared ground is notation. Labanotation writes movement as symbols @guest2005, and code turns musical thought into a sign that can be read as a score @magnusson2011. In Cordelia, every named process already describes a movement in time and space, such as a musical sequence, an expressive timing or a trajectory between speakers, which dancers can interpret as performers interpret a score.

== Research questions

*Question 1: the solo (autoethnographic).* How does a self-built live coding language shape the compositional thinking and the performance of the composer who builds it?
- Which compositional decisions originate in the design of a personal tool rather than in the needs of a piece?
- How can a live coding language balance poetic expression, fast response and functionality?
- What role does memory play in this balance under the pressure of live performance?

*Question 2: the collaboration with dancers (interdisciplinary).* How can a composer's personal system become a shared ground with another discipline, and how does this collaboration transform the system in return?
- Which elements of a musical structure written as code, such as cycles, dynamics, space and density, can dancers who do not read code receive and turn into movement?
- Which parameters become a shared language with dancers, and which are replaced by their own?
- How does the encounter with movement change the definitions of the language and the way the composer writes?

== Methodology

The research is practice-based and uses autoethnography as its main method: I document through video,#footnote[All participants give written consent for filming and recording.] code, score and journaling, and analyse my own process of building and using Cordelia while creating new work.

- *Solo.* Its aim is to find the balance between the poetic and the functional sides of a live coding language, with memory as the criterion: a language loses its function when it becomes too poetic to be remembered under the pressure of performance. The research consists of four activities:
	+ Process documentation: after each working session, a journal entry records the decisions taken and their reasons; every code change is saved with its date.
	+ Recorded performances: each performance is filmed with a screen recording of the code, which I then annotate: which code I chose, forgot or avoided, and how quickly I could change direction.
	+ Comparative study: I compare the vocabularies of other live coding languages with Cordelia's, to see which naming choices are personal and which are shared conventions.
	+ Audience questionnaire: a short questionnaire after each performance asks how far the projected code was readable and whether it helped the audience follow the music.

	After each performance, the vocabulary is revised according to these results. Parameters and sections of code that the dancers later receive are defined in this phase, so this research on poetic language prepares the ground for the work with choreography.

- *Choreographic piece.* The piece is developed with dance students of the Conservatoire and the dancer Mélisande Tonolo. Students are reached through the dance department's existing formats, in contact with its head, Natalie Gordon: the third-year bachelor project _Solo not Solo_, in which each dancer collaborates with another discipline; a NextDoors project open to dance, music and drama students; and open workshops for bachelor and master dance students. Participation is voluntary, so the piece is designed for a variable group around one fixed dancer. The work is organised in four residency blocks at the KCA between October 2028 and April 2029.
	- Block 1 (3 days, October 2028) presents Cordelia as a method. Each parameter is associated with movement and examined in its possible variations. A parameter can be given to a dancer or to a part of the body. Live coding becomes a written variation to follow, anticipate or resist. The code is then associated with movement in silence, the sound is heard on its own, and the three are combined.
	- Block 2 (3 days, December 2028) repeats this combination. Transmission stays one-way, from the writing to the dancers.
	- Block 3 (4 days, February 2029) makes it two-way. I live code in response to the dancers' choices and the shared vocabulary established, and movements that the language cannot yet express become new definitions in Cordelia.
	- Block 4 (5 days, April 2029) fixes the material into a piece, with multichannel space as part of the dramaturgy. It ends with a public showing at the Royal Conservatoire Antwerp.

The material analysed is the video of every session and performance, the code written during each activity, Cordelia's version history, and my research journal. Scores in different formats are produced, conventional notation and graphic representations, which together propose a model for documenting and sharing works. I investigate four things: which code I use live, forget or avoid in the solo; the moments where movement follows a cycle, anticipates a variation or diverges from it; which Cordelia parameters the dancers prefer, adopt or replace with their own; and which definitions in Cordelia were changed or added because of the dancers.

== Reporting

Monthly supervision meetings with Dago Sondervan review the documentation. An online research page is updated after each phase. Interim results are presented at CREATIE's Convergence seminar (the solo in autumn 2028, the dance blocks in spring 2029). An interim report follows year one, and a final report presents the answers to both questions. The results guide the revision of Cordelia during the project and are gathered into a typology of what a personal environment can transmit, what stays bound to its author, and what it receives from another discipline.

== Output

- A solo with live coding, presented at the KCA, ICLC and ICSC 2028.
- A choreographic piece with live coding, presented at the KCA at the end of April 2029.
- A multi-format score for each piece.
- An open-source release of Cordelia.
- A video resource edited from the sessions.
- Two workshops with students of the Conservatoire.
- An academic article for TENOR, ICLC or NIME, presented at CREATIE's Convergence seminar.

#bibliography("references.yml", title: "References", style: "apa")