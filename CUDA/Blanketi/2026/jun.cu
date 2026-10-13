/*

Na programskom jeziku C/C++, korišćenjem CUDA tehnologije, napisati program koji
u matrici A, dimenzija MxN, koja predstavlja temperature očitane sa mreže
termalnih senzora raspoređenih u šumi, pronalazi potencijalne centre požara.

Svaki element matrice predstavlja temperaturu izmerenu odgovarajućim senzorom.

Senzor se smatra potencijalnim centrom požara ukoliko je njegova temperatura
veća od temperatura svih osam susednih senzora (levo, desno, gore, dole,
dijagonalno).

Nakon detekcije, odrediti ukupan broj potencijalnih žarišta u šumi.

Prilikom implementacije obratiti pažnju na efikasnost paralelizacije i
optimizaciju pristupa memoriji.

Omogućiti pozivanj kernela za matrice proizvoljne veličine.

*/