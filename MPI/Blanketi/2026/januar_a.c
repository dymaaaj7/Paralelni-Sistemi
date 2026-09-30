/*

Napisati MPI program koji realizuje množenje matrice Anxs i matrice Bsxk, čime
se dobija rezultujuća matrica C.

Program pronalazi i prikazuje i proizvod svake vrste matrice B.

Matrice A i B se inicijalizuju u master procesu.

Master proces šalje svakom procesu celu matricu A.

Matrica B je podeljena u blokove po kolonama (k je deljivo sa p) i to tako da
proces P, dobija kolone sa indeksima l, l mod p-i tj. kolone sa indeksima
i, i+p, +2....... i+k-p.

Predvideti da se slanje kolona matrice B svakom procesu obavlja odjednom i
direktno iz matrice B.

Svaki proces obavlja odgovarajuća izračunavanja i učestvuje u generisanju
rezultata.

Rezultate programa prikazati u proizvoljnom procesu.

Zadatak rešiti korišćenjem grupnih operacija.


*/