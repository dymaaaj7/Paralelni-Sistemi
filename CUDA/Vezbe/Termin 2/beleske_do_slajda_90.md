# CUDA beleške — slajdovi 69–90 (Termin 2): Tipovi promenljivih i memorija

> Nastavak: `Termin 1/beleske_do_slajda_68.md` • PDF: `cs_CUDA_III_1.2.pdf`
> Do kraja termina 2 na vezbama: do slajda 90 — "Paralelna memorijska arhitektura (1)".

---

## 1. Memorija — izazov (sl. 69–70)

- Brzo računanje ništa ne vredi ako se podaci ne stižu dovoljno brzo prebacivati.
- Brza memorija je skupa → **hijerarhijski dizajn memorije** (spora-velika na dnu, brza-mala na vrhu).
- Brzina se oslanja na **lokalnost podataka**:

```text
temporalna  — ako si koristio podatak, uskoro ćeš opet (isti podatak)
prostorna   — ako si koristio podatak, uskoro ćeš i susedne (isti blok memorije)
```

- CPU vs GPU (sl. 70): CPU ima velike keševe i kompleksnu kontrolu toka; GPU uložio u **obrađivače** — zato lokalnost i šema pristupa memoriji na GPU-u presudno utiču na brzinu.

## 2. Koalesced (srastao) pristup memoriji (sl. 71–72) → `primer1.cu`

**Dobro** (sl. 71): susedne niti pristupaju **susednim** elementima:

```text
keš linija:  [ x[0]  x[1]  x[2] ... x[31] ]
               ▲     ▲     ▲          ▲
warp niti:   T0    T1    T2   ...   T31      → 1 transfer za ceo warp ✅
```

**Loše** (sl. 72): niti pristupaju elementima razmaknutim za korak ("strided" access):

```text
T0 ──► x[0]      T1 ──► x[1000]      T2 ──► x[2000]   ...
       │                │                   │
   keš linija 1     keš linija 2        keš linija 3   → 32 transfera ❌
```

U primerima: `x[tid] = threadIdx.x;` (dobro) vs `x[1000*tid] = threadIdx.x;` (loše).
**Isto važi i za cikličnu distribuciju iz termina 1** (`i * BLOCKSIZE + threadIdx.x`) — zato je ona dobra šema!

## 3. Globalni nizovi (sl. 73)

- Žive u "velikoj" (globalnoj) memoriji uređaja; **alocira ih host** (`cudaMalloc`) i host drži pokazivače.
- Postoje dok ih host ne oslobodi (`cudaFree`).
- **Pravilo:** blokovi se izvršavaju u proizvoljnom redosledu → ako jedan blok menja element niza, **nijedan drugi blok ne sme da čita niti menja taj isti element** (jedan element — jedan blok).

## 4. Globalne promenljive (sl. 74–75)

```c
__device__ int reduction_lock = 0;   // globalna promenljiva NA GPU-u
```

- `__device__` prefiks kaže nvcc-u: promenljiva je na GPU-u, ne na CPU-u.
- Bilo koji kernel je može čitati i modifikovati; **životni vek = životni vek aplikacije**.
- Host joj pristupa preko: `cudaMemcpyToSymbol` / `cudaMemcpyFromSymbol`, ili `cudaMemcpy` + `cudaGetSymbolAddress`.

## 5. Konstante (sl. 76–77)

```c
__constant__ float coefficients[9];   // kerneli smeju samo da ČITAJU
```

- Inicijalizuje ih **host** (iste `*ToSymbol`/`*FromSymbol` rutine).
- **64KB** ukupno za konstante, ali **svaki SM ima 8–10KB keša** za njih.
- Kada **sve niti čitaju istu** konstantu → brzina kao čitanje iz **registra** (broadcast).
- Ne troše registre → dobro za smanjenje broja potrebnih registara.

**Run-time vs compile-time konstante:**

```c
#define PI 3.1415926f     // compile-time — ugrađuje se u kod, ne troši ništa
a = b / (2.0f * PI);
```

- `f` sufiks = jednostruka preciznost, jer u C/C++ važi `single × double = double` — bez `f` izraz bi "povukao" double (na GPU-u sporije).

## 6. Registri (sl. 78–79) → `primer2.cu`

- Podrazumevano se **individualne lokalne promenljive kernela smeštaju u registre** — najbrže.
- Primer (sl. 78): Laplace-ov operator — 2D stencil gde svaka nit računa jednu tačku (naš `primer2.cu`).

**Brojke za zapamtiti (po SM):**

| Stvar                      | Vrednost                |
| -------------------------- | ----------------------- |
| 32-bitnih registara        | 64K                     |
| Registara po niti (max)    | 255                     |
| Niti po SM (max)           | 2048                    |
| Niti po bloku (max)        | 1024                    |
| "fat" niti (max registara) | 255 reg → samo 256 niti |
| "thin" niti (max niti)     | 2048 niti → samo 32 reg |

- Ako zatreba više registara nego što ima → **spill**: prvo L1 keš, pa memorija uređaja → **latenca**!

## 7. Lokalni nizovi (sl. 80–82)

- **Mali** nizovi (npr. `float ut[3]`) → kompajler ih pretvori u skalare i smesti u **registre** (sl. 81).
- **Veći/komplikovaniji** → **lokalna memorija**: svaka nit ima **privatnu kopiju**, ali fizički živi u L1 kešu (pa tek onda u memoriji uređaja).
- Ograničenje: **48kB L1** = 12k 32-bitnih promenljivih → **samo 12 po niti** ako blok ima 1024 niti.

## 8. Deljiva memorija (sl. 83–84)

```c
__shared__ int   x_dim;      // deljivo SVIM nitima u bloku
__shared__ float x[128];
```

- Jedini način da niti **komuniciraju** (unutar bloka!) + korisno za **re-use** podataka.
- Ako blok ima više warpa — ne zna se kad koji warp kreće → **mora sinhronizacija**:

```text
T0 ── piše x ──┐
T1 ── piše x ──┤   __syncthreads()   ──► barijera: niko ne ide dalje
T2 ── piše x ──┤                        dok SVI ne stignu do nje
T3 ── piše x ──┘
T0 ───────────── čita x ──► sada je sigurno (svi su zapisali)
```

- **Dinamička** deljiva memorija: ukupna veličina se zada opcionim trećim argumentom poziva:

```c
kernel<<<blocks, threads, shared_bytes>>>(...);
```

## 9. Read-only nizovi (sl. 85)

```c
const float * __restrict__ u1;   // "nepromenljiv niz, nema preklapanja"
```

- Konstante = sve niti čitaju **istu** vrednost; read-only niz = niti čitaju **različite** elemente ali **ne menjaju** ih.
- `const __restrict__` kaže kompajleru da smetažnije optimizuje — hardver koristi brže instrukcije.

## 10. Kvalifikatori promenljivih — ZA NAUCITI NAPAMET (sl. 86)

| Deklaracija                     | Memorija  | Opseg | Životni vek |
| ------------------------------- | --------- | ----- | ----------- |
| `__device__ __shared__ int x`   | deljiva   | blok  | blok        |
| `__device__ int x`              | globalna  | grid  | aplikacija  |
| `__device__ __constant__ int x` | konstanta | grid  | aplikacija  |

- Automatske promenljive (bez kvalifikatora) → **registri** (osim velikih struktura/statičkih nizova → lokalna memorija).
- Pokazivači mogu pokazivati samo na objekte iz **globalne** memorije.
- `__device__` je opcion kad već stoji `__shared__` ili `__constant__`.

## 11. Hijerarhija memorije (sl. 87–89)

```text
                  ┌──────────────┐
                  │  Registrovi  │  najbrže, par stotina po niti
                ┌─┴──────────────┴─┐
                │   Deljiva memorija│  kB, po bloku, uz __syncthreads()
              ┌─┴───────────────────┴─┐
              │ L1 keš / lokalna memorija│  spill registara, lokalni nizovi
            ┌─┴───────────────────────────┴─┐
            │       Globalna memorija (GB)      │  cudaMalloc, sporija
            └───────────────────────────────────┘

   sa strane:  konstantna memorija (64KB + keš po SM)
               texture memorija (za slike — kasnije u kursu)
```

## 12. Paralelna memorijska arhitektura (1) — banke (sl. 90)

- Memorija je **preklopljena (interleaved) i podeljena u banke** — i globalna i deljiva. Ključno za veliki propusni opseg.
- **Svaka banka opslužuje jedan zahtev u jednom ciklusu** → cela memorija istovremeno opslužuje onoliko zahteva koliko ima banaka.

```text
  Deljiva memorija = 16/32 banke:

  Banka:   B0  B1  B2  B3 ... B15
           │   │   │   │       │
  warp:   T0  T1  T2  T3 ... T15      svi u različite banke
                                      → sve u 1 ciklusu ✅

  sukob:  T0─►B0   T16─►B0           dva istovremena pristupa ISTOJ banci
           └── bank conflict ──┘      → SERIJALIZUJU se (red) ❌
```

- **Više simultanih pristupa istoj banci = konflikt** → pristupi se serijalizuju (jedan po jedan) → usporavanje.
