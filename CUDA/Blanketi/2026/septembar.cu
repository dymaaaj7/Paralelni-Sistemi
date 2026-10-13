/*
Na programskom jeziku C/C++, korišćenjem CUDA tehnologije napisati program koji
nad matricom A dimenzija MXN koja predstavlja šumu, izračunava novu matricu B
nakon jednog koraka širenja šumskog požara.

Svaki element može imati vrednost 0 za prazan deo šume, 1 za neoštećeno drvo i
vrednost 2 koja predstavlja zapaljeno drvo.

Program za svaki element računa novo stanje tako da neoštećeno drvo (1) prelazi
u zapaljeno (2), ukoliko se u njegovom okruženju od 8 suseda (levo, desno, gore,
dole i dijagonalno) nalazi bar tri elementa čija je vrednost zapaljeno drvo,
zapaljeno drvo pretvara se u prazan deo šume (0), dok prazan deo šume ostaje
neizmenjen.

Obratiti pažnju na efikasnost i pretpostaviti da šuma može da bude proizvoljnih
dimenzija.

*/