/*

Na programskom jeziku C/C++, korišćenjem CUDA tehnologije, napisati program koji
nad nizom A, dužine n, koji predstavlja podatke sa seizmičkog senzora (amplitudu
talasa u jedinici vremena), izračunava filtrirani niz B, primenom klizne srednje vrednosti (prosečna vrednost m elemenata sa centrom na trenutnom elementu),
preko unapred definisanog prozora širine m.

Nakon filtriranja, odrediti da li je u prozoru dužine m detektovan potencijalni zemljotres, korišćenjem unapred definisanog praga T, koji predstavlja minimum
signala koji se smatra potresom.

Ukoliko je potencijalan zemljotres detektovan, zapamtiti vreme kada se on desio
u nizu C.

Obratiti pažnju na efikasnost paralelizacije.

Omogućiti pozivanje kernela za nizove proizvoljne veličine.

*/