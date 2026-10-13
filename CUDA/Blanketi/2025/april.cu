/*

Korišćenjem CUDA tehnologije na programskom jeziku C / C++ napisati program koji detektuje i prebrojava otkucaje srca iz niza podataka koji predstavljaju EKG
signal.

Signal je niz realnih brojeva koji predstavljaju napon u jedinici vremena
pročitan sa EKG uređaja.

Otkucaj srca je predstavljen lokalnim maksimumom, čija je vrednost veća od
susednih vrednosti sa leve i desne strane i premašuje unapred definisan prag a,
kako bi se izbegli šumovi.

Obratiti pažnju na efikasnost paralelizacije.

Omogućiti pozivanje kernela za nizove proizvoljne veličine.

*/