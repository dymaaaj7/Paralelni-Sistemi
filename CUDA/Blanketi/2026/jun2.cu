/*

Na programskom jeziku C/C++, korišćenjem CUDA tehnologije, potrebno je
implementirati program koji poredi dva niza merenja X i Y dužine n, dobijena sa
dva senzora koji mere istu veličinu.

Program formira niz R, gde se upisuje 1 ukoliko se merenja razlikuju za više od
dozvoljene tolerancije t, a 0 u suprotnom.

Paralelnom redukcijom prebrojati neslaganja i ukoliko ih je više od q procenata,
prijaviti da je jedan od senzora neispravan.

Obratiti pažnju na efikasnost paralelizacije, kao i optimizaciju pristupa
memoriji.

*/