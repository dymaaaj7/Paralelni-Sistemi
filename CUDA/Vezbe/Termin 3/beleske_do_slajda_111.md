# CUDA beleške — Termin 3 (slajdovi 94–111): 2D adresiranje i zadaci sa matricama

> Nastavak: `Termin 2/beleske_do_slajda_90.md` • PDF: `cs_CUDA_III_1.2.pdf` (sl. 94–111)
> Beleške ređene **po blanket zadacima** (2025/2026): iz ovog poglavlja ispit traži **2D adresiranje** (3 zadatka) i **banke** (uvod u redukciju). Transponovanje, tajlovi i padding — ne padaju na blankettima (sekcija 6).
> Šablon u direktorijumu: `transpose_naive.cu` • (extra, ne za ispit: `transpose.cu`)

---

## 1. Adresiranje niti — 1D (sl. 94)

Poznato iz termina 1, samo kroz `dim3`:

```c
__global__ void kernel1(float *idata, float *odata)
{
    int i = blockIdx.x * blockDim.x + threadIdx.x;
    odata[i] = func(idata[i]);
}
dim3 gridDef1(100, 1, 1);    // 100 blokova
dim3 blockDef1(256, 1, 1);   // 256 niti po bloku → ukupno 25600 niti
```

## 2. Adresiranje niti — 2D (sl. 95) — ★ NAJVAŽNIJE SA OVOG TERMINA

```c
__global__ void kernel2(float *idata, float *odata, int pitch)
{
    int x = blockIdx.x * blockDim.x + threadIdx.x;   // KOLONA → .x komponente
    int y = blockIdx.y * blockDim.y + threadIdx.y;   // VRSTA  → .y komponente
    int i = y * pitch + x;
    odata[i] = func(idata[i]);
}
dim3 gridDef2(3, 2, 1);    // grid 3×2 bloka
dim3 blockDef2(5, 3, 1);   // blok 5×3 niti
```

```text
gridDef2(3,2) — 3 kolone × 2 reda BLOKOVA      blockDef2(5,3) — blok od 5×3 NITI

  grid ──►  ┌───────┬───────┬───────┐            blok ──►  ┌─────────────────┐
            │ (0,0) │ (1,0) │ (2,0) │                      │ (0,0) ... (4,0) │
            ├───────┼───────┼───────┤                      │   ...           │
            │ (0,1) │ (1,1) │ (2,1) │                      │ (0,2) ... (4,2) │
            └───────┴───────┴───────┘                      └─────────────────┘
```

**Zašto `i = y * pitch + x`?** Matrica u memoriji JE jedan 1D niz, red po red:

```text
matrica 5×3, pitch = 5 (broj kolona):

  y=0:   m[0]  m[1]  m[2]  m[3]  m[4]     ← i = 0*pitch + x
  y=1:   m[5]  m[6]  m[7]  m[8]  m[9]     ← i = 1*pitch + x
  y=2:  m[10] m[11] ...
```

- `pitch` = broj elemenata u redu (razmak do susednog reda). Kod zadataka se obično zove `N` (broj kolona): `i = r * N + c`.
- **Tipična greška:** formula za vrstu koristi `.y`, a za kolonu `.x` komponente — ne mešati!

## 3. Koalesced pristup u 2D — "obratite pažnju na efikasnost"

Skoro svaki blanket traži "obrati pažnju na efikasnost paralelizacije" — za matrice to znači:

- Niti warpa su susedne po `threadIdx.x` (x je najbrža dimenzija) → ako rade po formuli `A[r*N + c]`, susedne niti čitaju **susedne elemente u redu** → **koalesced** ✅
- Ako bi niti čitale "po koloni" (`A[c*M + r]`) → korak između niti = M reči → **strided** ❌ (32 keš linije umesto 1)

Isto pravilo ukratko za svaku memoriju (sl. 104–107, ponovljeni 90–93):

| Pristup | Efekat |
| --- | --- |
| susedne niti → susedne reči (stride 1) | bez konflikata ✅ |
| slučajan, ali različite banke | bez konflikata ✅ |
| stride = 2 | 2 niti po banci → 2× usporavanje ❌ |
| stride = 8 | 8 niti po banci → 8× usporavanje ❌ |

## 4. ŠABLON ZA ZADATKE SA MATRICAMA (3 od 10 blanketa!)

Ovo je kostur koji koriste **2026 jun** (požar), **2026 septembar** (širenje požara), **2025 oktobar2** (zalivanje):

```c
#define BLOCK 16                        // 16×16 = 256 niti (preporuka sa sl. 145)

__global__ void obrada(float *A, float *B, int M, int N)
{
    int r = blockIdx.y * blockDim.y + threadIdx.y;   // VRSTA  → .y
    int c = blockIdx.x * blockDim.x + threadIdx.x;   // KOLONA → .x

    if (r < M && c < N) {                // ← OBAVEZNO: proizvoljne dimenzije!
        int i = r * N + c;               // element A[r][c]

        // ... logika zadatka (susedi, prag, brojanje) ...

        B[i] = nova_vrednost;            // novo stanje u DRUGU matricu!
    }
}

// host strana — zaokruživanje naviše u 2D (kao +127 iz T1):
dim3 block(BLOCK, BLOCK);
dim3 grid((N + BLOCK - 1) / BLOCK, (M + BLOCK - 1) / BLOCK);
obrada<<<grid, block>>>(d_A, d_B, M, N);
```

**Susedi** — srž logike (jun i septembar gledaju 8 suseda):

```text
              (r-1,c-1) (r-1,c) (r-1,c+1)
              (r  ,c-1)  (r,c)!  (r  ,c+1)
              (r+1,c-1) (r+1,c) (r+1,c+1)

pristup:  A[(r±1) * N + (c±1)]   — uz proveru ivica!
```

```c
// gore-levo postoji samo ako nismo na ivici:
float gore_levo = (r > 0 && c > 0)     ? A[(r-1)*N + c-1] : 0.0f;
float dole      = (r < M-1)            ? A[(r+1)*N + c]   : 0.0f;
// ... tako za svih 8
```

**Zašto se piše u matricu B, a ne nazad u A?** Blokovi se izvršavaju paralelno i u proizvoljnom redosledu (pravilo iz T2, sl. 73) — neko bi pročitao već promenjeno stanje suseda. Svi čitaju staru matricu A, pišu novu B.

Kako se blanketi uklapaju u šablon:

| Blanket | Logika koja se ubaci u kostur |
| --- | --- |
| 2026 jun (centar požara) | element strogo veći od svih 8 suseda → žarište; na kraju ukupan broj (parcijalno po nitima + zbir, ili `atomicAdd`) |
| 2026 septembar (širenje požara) | prebroj koliko od 8 suseda gori (==2): 1→2 ako ≥3, 2→0, 0→0 |
| 2025 oktobar2 (zalivanje) | varijanta B: **nit = vrsta** (saksija), unutrašnja `for` po kolonama (sati) — traži poslednje uspešno zalivanje i broji sate |

## 5. Memorija u bankama — ukratko (sl. 104–107)

- Memorija (i globalna i deljiva) podeljena je u **32 banke**; uzastopne 32-bitne reči idu u uzastopne banke.
- **Jedna banka opslužuje jedan zahtev po ciklusu** → bez konflikata ceo warp ide u jednom ciklusu.
- **Više niti istovremeno u istu banku = konflikt** → pristupi se **serijalizuju** (toliko koraka koliko niti deli banku).
- Konflikti su mogući samo **unutar warpa**.

```text
B0  B1  B2  B3 ... B31        ← banke
 │   │   │   │        │
T0  T1  T2  T3 ... T31        ← warp, svaki u svoju → 1 ciklus ✅

stride 2:  T0─►B0  T16─►B0  → po 2 niti u banci → 2 koraka ❌
```

→ **Ovo se vraća u `cs_CUDA_2.pdf`:** redukcija verzija 2 ima bank konflikte u deljivoj memoriji, verzija 3 ih rešava — zato ovo shvati sada.

## 6. Šta je namerno preskočeno (i zašto)

Sa slajdova 96–111 nije u beleškama jer **ne pada na blankettima** (0/10):

- transponovanje preko deljive memorije i tajlova (sl. 96–103),
- konačan kernel sa paddingom `BLOCK_DIM+1` (sl. 108–111) → `transpose.cu` je tu ako te zanima.

Ako padne **teorijsko pitanje**, ideja u dve rečenice: matrica se seče na tajlove 32×32, blok učita tajl u deljivu memoriju (koalesced), pa ga upiše transponovano (koalesced); pristup po koloni deljive memorije šalje ceo warp u istu banku (ofset = 32), pa se ubaci +1 kolona (padding) da se poravnanje razbije.

## 7. Pitanja za samoproveru

1. Kako se iz `blockIdx`, `blockDim`, `threadIdx` dobiju `r` (vrsta) i `c` (kolona)? Koje komponente idu u koju formulu?
2. Zašto matrica M×N u memoriji koristi `i = r * N + c`? Šta bi bilo `pitch`?
3. Zašto uvek `if (r < M && c < N)` i kako se računa grid za proizvoljnu veličinu? (ceil deljenje po obe dimenzije)
4. Kako nit pristupa 8 susedima elementa (r, c) i koje su provere ivica potrebne?
5. Zašto se rezultat piše u novu matricu B, a ne nazad u A?
6. Kada je pristup memoriji koalesced, a kada strided? Šta je to bank konflikt i šta se dešava sa konfliktnim pristupima?
7. Zašto stride = 8 daje 8-struki konflikt?

---

> **Sledeće:** `cs_CUDA_2.pdf` — warp divergence + **paralelna redukcija u 4 verzije** (3 blanket zadatka!), pa `cs_CUDA_III_1.2.pdf` slajdovi 147–162 (atomics, race, histogram).
> Preskočeno za ispit: III 112–146 (množenje matrica — 0/10 zadataka).
