/*

Korišćenjem CUDA tehnologije na programskom jeziku C/C++ napisati program koji
detektuje biljke koje nisu zalivene u periodu od 5 sati, da bi korisnik mogao da
dopuni njihove posude sa vodom.

Podaci o vlažnosti zemljišta u saksijama su upamćeni u matrici A dimenzija MxN.

Svaka vrsta matrice sadrži podatke o jednoj saksiji, dok su po kolonama upisane vrednosti vlažnosti sa senzora na svakih sat vremena.

Vrednost vlažnosti zemljišta manja od 0.5 (u opsegu od 0.0-1.0) i manja od
prethodnog merenja se smatra nedovoljnom.

Za svaku biljku odrediti protekli period od prethodnog uspešnog zalivanja.

Obratiti pažnju na efikasnost paralelizacije i pozivanje kernela za proizvoljnu
veličinu matrice.

*/