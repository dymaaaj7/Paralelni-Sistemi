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
