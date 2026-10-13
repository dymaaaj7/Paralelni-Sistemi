/*

Na programskom jeziku C/C++, korišćenjem CUDA tehnologije, potrebno je
implementirati program koji obrađuje stanje robe u skladištu, zadato preko dva
niza dužine n: celobrojnog niza D sa brojem dana do isteka roka trajanja artikla
(negativna vrednost znači da je rok istekao) i realnog niza C sa redovnim
prodajnim cenama.

Program formira niz P sa važećim cenama: 0 za istekle artikle, popust od 60% za
rok kraći od 7 dana, popust od 30% za rok do 30 dana i puna cena inače.

Paralelnom redukcijom izračunati ukupnu vrednost robe po važećim cenama, ukupan
gubitak (zbir redovnih cena isteklih artikala) i broj artikala sa popustom od
60%.

Obratiti pažnju na efikasnost implementacije.

*/