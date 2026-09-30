/* Napisati MPI program koji realizuje množenje matrice Amxk i vektora bk, čime
se dobija i prikazuje rezultujući vektor c.

Takodje, program pronalazi i prikazuje minimalnu vrednost elemenata svake vrste
matrice A.

Elementi matrice A se inicijalizuju u root procesu, dok su elementi vektora b
inicijalizovani u svim procesima.

Izračunavanje se obavlja tako što master proces šalje svakom procesu po s
susednih kolona matrice A (s-zadata konstanta).

Svi elementi kolona matrice A se šalju odjednom i to direktno iz matrice A.

Minimalna vrednost elemenata svake vrste matrice A se pronalazi nakon
distribuiranja vrednosti matrice A.

Svi procesi učestvuju u izračunavanjima potrebnim za generisanje rezultata
programa.

Zadatak rešiti primenom grupnih operacija.
*/