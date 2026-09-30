/*

Napisati MPI program koji će omogućiti komunikaciju samo procesa u drugoj vrsti
matrice procesa u kvadratnoj mreži procesa (√p * √p, p je ukupan broj procesa)
kreiranjem komunikatora.

Master proces ove grupe šalje svim procesima grupe po jednak broj elemenata
sporedne dijagonale matrice X (n deljivo sa p), direktno iz matrice X
korišćenjem grupnih operacija.

Izračunati i prikazati identifikatore procesa koji pripadaju novom komunikatoru,
kao i maksimum elemenata matrice X u svakom procesu.

*/