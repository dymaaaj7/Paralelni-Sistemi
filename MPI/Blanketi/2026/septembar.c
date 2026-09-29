/*
Napisati MPI program koji na osnovu matrica A i B, generiše matricu C = A + B.

Matrice A i B, kao i skalarna vrednost a, inicijalizuju se u master procesu.

Broj procesa je p i uređeni su kao matrica procesa q* q (q2 = p, pri čemu je n
deljivo sa q).

Master proces distribuira odgovarajuće blokove dimenzija (n/q) × (n/ q) iz
matrica A i B svim procesima na način prikazan na slici za n=8 i p-16.

Nakon distribuiranja, svaki proces obavlja lokalno izračunavanje nad svojim
blokom i učestvuje u generisanju konačnog rezultata.

Predvideti da se slanje delova matrica svakom procesu obavlja direktno iz
matrica A i B korišćenjem Point-to- Point operacija.

Ostatak zadatka implementirati korišćenjem grupnih operacija.

DODATI



!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!



SLIKU
*/