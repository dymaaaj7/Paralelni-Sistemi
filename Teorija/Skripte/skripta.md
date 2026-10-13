# Paralelni sistemi – skripta

## Lekcija 1: Uvod

### 1. Osnove (slajdovi 3–29, ukratko)

Definicija. Paralelni računar je skup procesnih elemenata (procesora) koji međusobno sarađuju i komuniciraju radi bržeg rešavanja nekog problema.

Nivoi paralelizma:

- paralelizam na nivou bitova
- paralelizam na nivou instrukcija (protočnost, superskalarni procesori, VLIW) i
- paralelizam na nivou zadataka (procesi, taskovi). Vise procesa istovremeno resava problem i danas je prihvacen trend kod racunara opste namene

Podela paralelnih računarskih sistema (PRS) u odnosu na način upravljanja:

- Programski upravljani (control driven, Von Neumann): redosled instrukcija određuje programski brojač.
- Upravljanje tokom podataka (data flow): instrukcija se izvršava čim su dostupni njeni argumenti (odozdo-na-gore).
- Upravljanje po zahtevu (reduction): izvršavaju se samo instrukcije čiji je rezultat potreban (s-vrha-na-niže).

Flinova klasifikacija Von Neumanovih raucnara (po broju tokova instrukcija i podataka):

- SISD (jedan tok instrukcija, jedan tok podataka): klasičan procesor, nema paralelizma.
- SIMD (jedan tok instrukcija, više tokova podataka): jedna kontrolna jedinica, procesori rade sinhrono istu instrukciju nad različitim podacima. Primer: sabiranje dve matrice.
- MISD (više tokova instrukcija, jedan tok podataka): praktično se ne koristi.
- MIMD (više tokova instrukcija, više tokova podataka): najopštiji i najmoćniji, procesori rade asinhrono, svaki ima svoju kontrolnu jedinicu.

Podela PS u odnosu na interprocesorsku komunikaciju

Zajednička (deljiva) memorija: globalni adresni prostor koji svi procesori mogu da čitaju i upisuju (može imati više banaka). Komunikacija se obavlja preko read i write operacija. UMA: isto vreme pristupa za sve procesore. NUMA: memorija je distribuirana po procesorima, pa je pristup lokalnoj memoriji brži. Komunikacija je jednostavna, ali je problem skalabilnost. Ovakvi sistemi su čvrsto spregnuti (multiprocesori).

Razmena poruka: svaki procesor ima sopstveni adresni prostor i ne može da pristupa tuđem. Komunikacija i sinhronizacija se obavljaju operacijama send i receive. Slanje poruke traži niz koraka (zaglavlje, kopiranje u bafer, slanje, prijem, kopiranje iz kernela u korisnički prostor), od kojih mnogi zahtevaju intervenciju OS-a, a sinhronizacija ide preko handshake protokola. Prednost je skalabilnost. Ovakvi sistemi su slabo spregnuti (multiračunari).

Konflikti i nedeterminisanost: komunikacija preko deljive memorije je brža od slanja poruka, ali istovremeni pristup istoj lokaciji dovodi do problema. Primer: x = 0, P1 radi x = x + 1, a P2 radi x = x + 2. Ako jedan procesor obavi ceo upis pre nego što drugi pročita x, rezultat je 3. Ako oba pročitaju x pre nego što bilo ko upiše, rezultat je 1 ili 2, zavisno od toga ko poslednji upisuje.

Uzrok je trka (race condition): dve naredbe u konkurentnim taskovima pristupaju istoj lokaciji, bar jedna upisuje, i nema garancije o redosledu. Rešava se sinhronizacijom pristupa, tj. uzajamnim isključivanjem (tada je x uvek 3). Delovi koda koji to zahtevaju su kritične sekcije i štite se zaključavanjem: LOCK(x), x = x + 1, UNLOCK(x).

Šta je programeru na raspolaganju:

- sekvencijalni jezik i paralelizirajući kompajler (danas se retko koristi)
- sekvencijalni jezik sa konstrukcijama za paralelizam (UPC, Unified Parallel C)
- sekvencijalni jezik sa kompajlerskim direktivama (OpenMP, industrijski standard)
- niti (Pthreads): programer deli program na niti koje pristupaju globalnim promenljivim
- paralelni programski jezici (Ada)
- biblioteke za komunikaciju pozivane iz C, C++, Fortrana: MPI (standard iz 1990-ih) i PVM (kraj 1980-ih)

---

### 2. Performanse paralelnih sistema (slajdovi 30–52, ovo se pita)

#### Ubrzanje i efikasnost

Ubrzanje: S(n) = T(1) / T(n)

Efikasnost: E(n) = S(n) / n, pri čemu je 0 ≤ E ≤ 1

T(1) je vreme izvršenja na jednom procesoru, a T(n) je vreme izvršenja na n procesora.

Sa porastom broja procesora ubrzanje raste (do neke granice n₀), a efikasnost opada. S(n)·E(n) je najbolja ocena kvaliteta, jer ubrzanje i efikasnost ne treba posmatrati odvojeno.

#### Amdalov zakon (fiksan obim problema)

Neka je α serijski deo programa (Ts = α·T(1)), a (1−α) deo koji se savršeno paralelizuje.

T(n) = α·T(1) + (1−α)·T(1)/n

S(n) = 1 / (α + (1−α)/n) = n / (1 + (n−1)·α)

Gornja granica ubrzanja je S(∞) = 1/α.

Primer: za α = 5% je S(∞) = 20.

Ako postoji overhead (komunikacija, sinhronizacija), vreme je T(n) = α·T(1) + (1−α)·T(1)/n + To(n). Tada ubrzanje posle nekog broja procesora počinje da opada.

Amdalov zakon je pesimističan: obim problema je fiksan, a serijski deo ograničava ubrzanje.

#### Gustafsonov zakon (obim problema raste sa brojem procesora)

Fiksira se vreme na paralelnom računaru: T(p) = α + (1−α) = 1. Tada je sekvencijalno vreme T(1) = α + p·(1−α).

S(p) = T(1) / T(p) = p − α·(p−1)

Primer: za α = 0.05 i p = 100 Amdal daje 20, a Gustafson 100 − 0.05·99 = 95.05. To znači da se za isto vreme može rešiti oko 95 puta veći problem.

Gustafson je optimističan. Serijski deo teorijski ne ograničava ubrzanje ako se problem skalira sa brojem procesora. Realno je primenljiv kad se višak procesora koristi za veći obim problema (naučne simulacije, trening za mašinsko učenje, modeliranje vremena i klime, obrada velikih grafova), tj. kad se povećava rezolucija, veličina skupa podataka ili kompleksnost modela.

Poređenje Amdala i Gustafsona:

- Obim problema: kod Amdala je fiksiran, kod Gustafsona raste sa brojem procesora.
- Stav: Amdal je pesimističan, Gustafson optimističan.
- Ubrzanje: kod Amdala je ograničeno (1/α), kod Gustafsona je skoro linearno.
- Značaj: Amdal je teorijska gornja granica, Gustafson je praktično relevantan u HPC.

#### Dodatno (nije u slajdovima, a pita se)

Super-linearno ubrzanje (S > n, odnosno E > 1) bez promene količine posla moguće je zbog keš efekta. Kad se podaci podele na više procesora, radni skup staje u privatne keševe, pa se smanjuje broj keš promašaja.

Karp-Flatt metrika (eksperimentalno određena serijska frakcija e):

e = (1/S − 1/p) / (1 − 1/p)

Ako e raste sa brojem procesora, raste overhead paralelizacije (komunikacija, sinhronizacija). Ako je e konstantno, ograničenje je ugrađeni serijski deo programa.

#### Primer: sabiranje 16 brojeva

Posmatra se vreme izračunavanja sume 16 brojeva na sistemu sa P procesora (svako sabiranje traje jednu vremensku jedinicu):

- P = 1: T = 15, S = 1, E = 1, S·E = 1
- P = 2: T = 8, S = 1.875, E = 0.94, S·E = 1.76
- P = 3: T = 6, S = 2.5, E = 0.83, S·E = 2.08
- P = 4: T = 5, S = 3, E = 0.75, S·E = 2.25
- P = 8: T = 4, S = 3.75, E = 0.47, S·E = 1.76

Sa 8 procesora se u poslednjim koracima većina procesora ne iskorišćava: ubrzanje je malo veće, ali efikasnost jako pada. Najbolji kompromis (S·E) je sa 4 procesora.

---

### 3. Tipični zadaci sa blanketa

Zadatak 1 je u skoro svakom blanketu. Najčešći oblici su:

1. Izračunati T, S, E za dato Ts, Tp i n (okt2-2026 1a).
2. Amdal i Gustafson za isti program (okt2-2026 1b, jun, okt, sep).
3. Koja optimizacija daje najbolje ubrzanje (jun2 1A): izračuna se novo T za svaku opciju i uporedi. Najbolja je ona koja smanjuje dominantni serijski deo.
4. Amdal sa overhead-om: S = 1 / (α + (1−α)/P + overhead(P)) (okt 1a, jun 1).
5. Dva dela različito ubrzana: T = serijski deo + deo1/S1 + deo2/S2 (jan 1).
6. Koliko procesora je najbolje kad komunikacija dodaje kašnjenje (okt3 1): izračuna se ukupno vreme za svaki broj procesora i uzme minimum.
7. Tvrdnje tačno ili netačno (sep 1a): Gustafson je skaliran obim, Amdal je fiksan obim, potpuno paralelizovan program ima ubrzanje n, efikasnost je S/n.
8. Super-linearno ubrzanje (apr, okt): keš efekat.
9. Poređenje dva programa preko Karp-Flatt e (apr 1b).

---

## Lekcija 2: Projektovanje paralelnih algoritama

### Fosterova metodologija

Ian Foster je 1995. predložio opštu metodologiju projektovanja paralelnih algoritama koja ima 4 koraka: dekompozicija, komunikacija, aglomeracija i preslikavanje.

Dekompozicija. Cilj je otkrivanje paralelizma. Ovo je jedini korak u kome se paralelizam detektuje, svi ostali ga samo redukuju. Postoje dva komplementarna izvora paralelizma:

- Podaci (domenska dekompozicija, data parallelism): podaci se razlažu na mnogo malih, po mogućnosti identičnih delova, a svaki deo se dodeljuje jednom primitivnom zadatku. Primer: trodimenzionalna matrica m×n×k. Gruba dekompozicija je k ravni (svaka ravan jedan zadatak), finija je n×k kolona, a najfinija je svaki element jedan zadatak (m×n×k zadataka), što daje najviše paralelizma.
- Izračunavanje (funkcionalna dekompozicija, task parallelism): koristi se kad nema visokog paralelizma po podacima, ali postoje različite operacije koje se mogu istovremeno obavljati, obično nad različitim podacima. Akcenat je na izračunavanju.

Fosterova lista za procenu dekompozicije:

- broj zadataka bar za red veličine veći od broja procesora
- što manje redundantnih izračunavanja i podataka
- zadaci približno istog obima
- broj zadataka raste sa obimom problema
- razmotriti više alternativnih dekompozicija (domensku i funkcionalnu)

Komunikacija. Zadaci mogu da zahtevaju podatke iz memorije drugog procesora, pa je potrebna razmena podataka. Komunikacija je posledica paralelizacije i predstavlja overhead koji se plaća. Može biti lokalna (zadatak dobija podatke od malog broja drugih zadataka) i globalna (od velikog broja). Fosterova lista za procenu komunikacije:

- svi zadaci imaju približno jednak obim komunikacije (nebalansiranost znači da se algoritam neće dobro skalirati)
- svaki zadatak komunicira sa malim brojem suseda
- komunikacija se obavlja konkurentno (više zadataka istovremeno)

Aglomeracija. Kombinovanje grupa od dva ili više zadataka u veće, kako bi se smanjio broj zadataka i potreba za komunikacijom. Prelazi se sa sitnozrnastog (fine grained) na srednjezrnasti (coarse grained) paralelizam. Svrha je poboljšanje performansi i pojednostavljenje programiranja. To je problem optimizacije, a ciljevi su često u suprotnosti pa se prave kompromisi.

Preslikavanje (mapping). Dodela zadataka procesorima, sa ciljem da se minimizuje ukupno vreme izvršenja. Smernice:

- zadaci koji mogu da se izvršavaju konkurentno dodeljuju se različitim procesorima
- zadaci koji često komuniciraju dodeljuju se istom procesoru
- svi procesori treba da dobiju istu količinu posla, jer procesor koji obavlja najviše posla određuje vreme rada celog sistema

Primer: obrada upita u bazi automobila (MODEL = Civic AND YEAR = 2001 AND (COLOR = Green OR COLOR = White)). Zadaci su filtriranja i spajanja tabela, a dekompozicija se prikazuje grafom zavisnosti zadataka. Prva dekompozicija je balansirano stablo: četiri filtriranja, pa dva spajanja (Civic AND 2001, White OR Green), pa završno spajanje. Najduži put ima 3 zadatka, pa je za zadatke od po 10 jedinica najkraće vreme 30, uz 4 procesora. Druga dekompozicija je lanac: White OR Green, pa AND 2001, pa AND Civic. Najduži put ima 4 zadatka, pa je najkraće vreme 40, a dovoljna su 2 procesora. Vreme izvršenja određuje najduži (kritični) put u grafu, a na preslikavanje utiče i to kako su zadaci raspoređeni po procesorima.

### PRAM modeli (apstraktni model računara sa deljivom memorijom)

PRAM (Parallel Random Access Machine) je idealan paralelni sistem koji se koristi za procenu performansi paralelnih algoritama nezavisno od realne mašine. Razlikuju se 4 modela, prema tome da li više procesora istovremeno može da čita ili upisuje u istu lokaciju:

- EREW: čitanje i upis su ekskluzivni
- CREW: čitanje je konkurentno, upis ekskluzivan
- ERCW: čitanje je ekskluzivno, upis konkurentan
- CRCW: i čitanje i upis su konkurentni

Istovremeno čitanje ne dovodi do problema, jer svaki procesor napravi kopiju sadržaja u svom registru. Problem je konkurentni upis. Sadržaj lokacije se može deterministički odrediti tako što se procesorima dodele prioriteti (upisuje se vrednost procesora sa najvišim prioritetom), tako što svi smeju da upišu ako su im vrednosti jednake, ili tako što se upisuje max, min, suma ili srednja vrednost.

Primer: pretraživanje liste od m elemenata sa N procesora. Korak 1 je čitanje x od strane svih procesora, korak 2 je sekvencijalno pretraživanje podliste od m/N elemenata, a korak 3 je upis nađenog indeksa. Složenost:

- EREW: O(N) + O(m/N)
- ERCW: O(N) + O(m/N)
- CREW: O(N) + O(m/N)
- CRCW: O(m/N)

Korak 1 je O(N) kad čitanje nije konkurentno, a korak 3 je O(N) kad upis nije konkurentan. Samo CRCW ima oba koraka u konstantnom vremenu.

### Primer: množenje matrica po Fosteru

Dekompozicija: svaki element c(ij) = zbir po k od a(ik)·b(kj) računa se nezavisno, pa se pravi n² primitivnih zadataka T(ij), a svaki ima O(n) izračunavanja. Daje maksimalan paralelizam, ali zahteva mnogo komunikacije.

Komunikacija: za jedan element c(ij) zadatku trebaju i-ta vrsta matrice A i j-ta kolona matrice B (po n elemenata), što znači intenzivnu komunikaciju.

Aglomeracija po vrstama: jedan zadatak računa celu vrstu matrice C. Izračunavanja po zadatku su O(n²), ali je svakom zadatku potrebna cela matrica B, pa su komunikacije intenzivne (O(n³)).

Aglomeracija po blokovima: zadaci se grupišu u blokove, tj. dekompozicija je na blokove. Ako je p procesora povezano u rešetku √p × √p, svaki procesor računa jedan blok dimenzija n/√p × n/√p. Za jedan blok matrice C potrebno je √p blok-vrsta matrice A i √p blok-kolona matrice B. Komunikacija po procesoru je O(n²/√p).

Preslikavanje: svaki blok se dodeljuje jednom procesoru. Izračunavanja po procesoru su O(n³/p), a komunikacije O(n²/√p). Sa porastom broja procesora p vreme izračunavanja se smanjuje, a komunikacije se smanjuju, ali sporije. Potrebno je da O(n³/p) > O(n²/√p), a da bi sistem bio skalabilan, obim problema treba da raste kao n = √p.
