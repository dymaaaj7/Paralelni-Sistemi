/*


Napisati MPI program koji na osnovu matrica Amxk vektora bk i vektora cm
generiše vektor d = Ab+c.

Matrica A i vektor bi e se inicijalizuju u master procesu.

Matrica A je distribuirana u blokove po vrstama (p-broj procesa, m je deljivo sa
p) i to tako da proces Pi dobija vrste sa indeksima l, l mod p=i (0 ≤i≤p-1) tj.
vrste sa indeksima i, i+p, i+2p,..., i+m-p.

Vektor cm je distribuiran po procesima tako da proces P, dobija elemente sa
indeksima 1, 1 mod p=i (0 ≤i≤p-1) tj. sa indeksima i, i+p, i+2p, ..., i+m -p.

Vektor b se šalje svim procesima u celini.

Slanje svih dodeljenih vrsta matrice A, kao i odgovarajućih elemenata vektora c
i b za pojedinačni proces Pi, obavlja se u po jednom slanju (odjednom) i to
direktno iz A, b i c.

Svaki proces obavlja odgovarajuća izračunavanja i učestvuje u formiranju
rezultata koji se generiše i prikazuje u master procesu.

Zadatak rešiti korišćenjem grupnih operacija.

Za objedinjavanje parcijalno izračunatih vrednosti iz procesa i kreiranje
konačnog vektora d u master procesu koristiti isključivo jednu grupnu operaciju.

Prikazati distribuciju vrednosti i tok izračunavanja po procesima na primeru
konkretnih vrednosti dimenzija matrica i broja procesa.

*/