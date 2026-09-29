/*

Napisati MPI program koji realizuje množenje matrice Amxk i matrice Bkxn, čime
se dobija rezultujua matrica C.

Množenje se obavlja tako što master proces šalje svakom procesu celu matricu A i
po n/p kolona matrice B (p- broj procesa, n deljivo sa p).

Elementi svih kolona matrice B koji se šalju svakom procesu, šalju se odjednom
direktno iz matrice B.

Svi procesi učestvuju u izračunavanjima potrebnom za generisanje rezultata
programa.

Zadatak realizovati korišćenjem grupnih operacija, osim za slanje kolona matrice
B za koje se koristi Point-to-Point operacije.

*/