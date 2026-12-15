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

---

## Lekcija 2: Projektovanje paralelnih algoritama

### Fosterova metodologija

Četiri koraka: dekompozicija, komunikacija, aglomeracija, preslikavanje.

Dekompozicija: otkrivanje paralelizma (jedini korak u kome se detektuje). Domenska (podaci se razlažu na male delove, svaki deo jedan zadatak) i funkcionalna (različite operacije koje se istovremeno izvršavaju). Zadataka treba bar za red veličine više od procesora, približno istog obima, bez redundancije.

Komunikacija: posledica paralelizacije i overhead. Zadatak treba da komunicira sa malim brojem suseda, uz približno jednak obim komunikacije i konkurentno.

Aglomeracija: spajanje zadataka u veće radi smanjenja broja zadataka i komunikacije (sitnozrnasto prelazi u srednjezrnasto).

Preslikavanje: dodela zadataka procesorima radi minimalnog vremena. Zadaci koji komuniciraju idu na isti procesor, nezavisni na različite, a opterećenje treba da bude ravnomerno, jer najopterećeniji procesor određuje vreme.

Vreme izvršenja određuje najduži (kritični) put u grafu zadataka.

### PRAM

Idealan model računara sa deljivom memorijom za procenu algoritama. Četiri modela po tome da li je čitanje i upis istovremeno moguć: EREW, CREW, ERCW, CRCW. Istovremeno čitanje je bezbedno, a konkurentni upis se rešava prioritetima, jednakim vrednostima ili upisom max, min, sume ili proseka.

Pretraživanje liste od m elemenata sa N procesora: EREW, CREW i ERCW daju O(N) + O(m/N), a CRCW daje O(m/N).

### Množenje matrica

Po elementima: n² zadataka sa O(n) izračunavanja, maksimalan paralelizam, ali mnogo komunikacije. Po vrstama: zadatak računa vrstu, ali mu treba cela B, pa je komunikacija intenzivna. Po blokovima: √p × √p procesora, blok n/√p × n/√p. Izračunavanja po procesoru su O(n³/p), a komunikacija O(n²/√p). Komunikacija opada sporije nego izračunavanje, a za skalabilnost obim problema treba da raste kao n = √p.
