# Paralelni sistemi – skripta (skraćeno)

## Lekcija 1: Uvod

### Osnove

Paralelni računar je skup procesora koji sarađuju i komuniciraju radi bržeg rešavanja problema.

Nivoi paralelizma: bitovi, instrukcije (protočnost, superskalarni procesori, VLIW), zadaci (procesi, taskovi). Danas je trend paralelizam zadataka.

Po načinu upravljanja: programski upravljani (Von Neumann, programski brojač), data flow (instrukcija se izvršava čim su dostupni argumenti, odozdo-na-gore) i reduction (izvršava se samo ono što je potrebno za rezultat, s-vrha-na-niže).

Flinova klasifikacija:

- SISD: jedan tok instrukcija, jedan tok podataka (klasičan procesor).
- SIMD: jedan tok instrukcija, više tokova podataka (procesori rade sinhrono istu instrukciju, npr. sabiranje matrica).
- MISD: više tokova instrukcija, jedan tok podataka (praktično se ne koristi).
- MIMD: više tokova instrukcija i podataka (asinhron rad, svaki procesor ima svoju kontrolnu jedinicu).

Po komunikaciji:

- Deljiva memorija: globalni adresni prostor, komunikacija preko read i write. UMA (isto vreme pristupa) ili NUMA (lokalna memorija brža). Jednostavna komunikacija, problem je skalabilnost. Čvrsto spregnuti sistemi (multiprocesori).
- Razmena poruka: svaki procesor ima svoj adresni prostor, komunikacija i sinhronizacija preko send i receive (korak po korak uz intervenciju OS-a). Skalabilno. Slabo spregnuti sistemi (multiračunari).

Konflikti: istovremeni pristup deljivoj lokaciji daje nedeterminisan rezultat. Primer: x = 0, P1 radi x = x + 1, P2 radi x = x + 2. Rezultat je 3, ali može biti i 1 ili 2 ako oba pročitaju x pre upisa. Uzrok je trka (race condition): dve naredbe pristupaju istoj lokaciji, bar jedna upisuje, bez garancije redosleda. Rešenje je sinhronizacija, tj. uzajamno isključivanje. Delovi koda koji to zahtevaju su kritične sekcije, a štite se zaključavanjem (LOCK i UNLOCK).

Šta je programeru na raspolaganju: paralelizirajući kompajler (retko), jezik sa konstrukcijama za paralelizam (UPC), kompajlerske direktive (OpenMP), niti (Pthreads), paralelni jezici (Ada), biblioteke za komunikaciju (MPI, PVM).

### Performanse

Ubrzanje: S(n) = T(1) / T(n)

Efikasnost: E(n) = S(n) / n, 0 ≤ E ≤ 1

Sa porastom broja procesora ubrzanje raste (do n₀), a efikasnost opada. Najbolja ocena je S(n)·E(n).

Amdalov zakon (fiksan obim problema, α je serijski deo):

S(n) = 1 / (α + (1−α)/n), S(∞) = 1/α

Sa overhead-om: T(n) = α·T(1) + (1−α)·T(1)/n + To(n), pa ubrzanje posle nekog n opada.

Gustafsonov zakon (obim problema raste sa brojem procesora):

S(p) = p − α·(p−1)

Primer: α = 0.05, p = 100: Amdal daje 20, Gustafson 95.05.

Amdal je pesimističan i daje gornju granicu, Gustafson je optimističan i skoro linearan (važi kad se višak procesora troši na veći problem).

Super-linearno ubrzanje (S > n): keš efekat, radni skup staje u privatne keševe.

Karp-Flatt (eksperimentalna serijska frakcija): e = (1/S − 1/p) / (1 − 1/p). Ako e raste sa p, raste overhead paralelizacije. Ako je konstantno, ograničenje je ugrađeni serijski deo.

Sabiranje 16 brojeva: sa 4 procesora T = 5 (S = 3, E = 0.75), sa 8 procesora T = 4 (S = 3.75, E = 0.47). Veći broj procesora ubrzava malo, a efikasnost jako pada.
