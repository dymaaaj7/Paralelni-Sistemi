/*

Na programskom jeziku C/C++, korišćenjem CUDA tehnologije, napisati program koji
proverava da li se korisnička lozinka L nalazi u bazi procurelih lozinki B,
dužine 32*n karaktera.

Baza B je u memoriji upamćena kao niz karaktera, u kojem svaka lozinka zauzima
tačno 32 bajta, pri čemu su kraće lozinke dopunjene nulama (10).

Prikazati korisniku upozorenje o bezbednosnom riziku ukoliko je pronađeno
poklapanje njegove lozinke.

Prilikom implementacije obratiti pažnju na efikasnost paralelizacije i omogućiti
pozivanje kernela za bazu lozinki proizvoljne veličine.

*/