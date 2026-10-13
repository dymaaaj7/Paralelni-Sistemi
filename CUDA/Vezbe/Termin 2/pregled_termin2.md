# CUDA — Termin 2: Tipovi promenljivih i memorija (pregled za ispit)

> Obuhvaćeno: prezentacija `cs_CUDA_III_1.2.pdf` slajdovi ~68–89 (od "Tipovi promenljivih i memorija"
> do početka "Paralelna memorijska arhitektura").
> Sledi: paralelna memorijska arhitektura (banke, konflikti), pa paralelna redukcija.

---

## Sažetak (redosled kao u prezentaciji)

1. **Memorija** — brzo računanje ne vredi bez brzog dopremanja podataka; hijerarhijski dizajn + temporalna i prostorna lokalnost.
2. **Coalescing** — niti rade u warpovima od 32; susedne niti → susedne adrese = jedan prenos (`x[tid]` dobro, `x[1000*tid]` loše).
3. **Globalni nizovi** — host ih alocira i prosleđuje; ako jedan blok menja element, nijedan drugi blok ne sme da ga dira.
4. **Globalne promenljive** — `__device__` u fajlu sa kernelima; vide svi kerneli, traju kao aplikacija; host pristupa preko `cudaMemcpyToSymbol`.
5. **Konstante** — `__constant__`; menjа ih samo host; 64KB + keš po SM; čitanje brzo kao registri kad sve niti čitaju isto — mesto za prag/toleranciju iz zadataka.
6. **Registri** — podrazumevano za lokalne promenljive; više registara po niti = manje niti na SM; ponestane → izlivanje u L1/lokalnu; snimi višekratno korištenu vrednost u registar.
7. **Lokalni nizovi** — privatni po niti; kompajler ih pretvara u skalare (registri) ili ih šalje u lokalnu memoriju (keširana u L1).
8. **Deljiva memorija** — `__shared__`, vidljiva svim nitima jednog bloka; sinhronizacija obavezna: upiši → `__syncthreads()` → čitaj tuđe; dinamička varijanta preko trećeg argumenta `<<<blocks, threads, bytes>>>`.
9. **Read-only nizovi** — `const __restrict__` za nizove koje kernel ne menja → brže hardverske putanje.
10. **Tabela kvalifikatora** — bez kvalifikatora: registar/nit/nit; `__shared__`: blok/blok; `__device__`: grid/aplikacija; `__constant__`: grid/aplikacija.
11. **Hijerarhija** — globalna (GB) → lokalna (L1) → konstantna (64KB + keš) → deljiva (kB) → registri.

---

## 1. Zašto uopšte pričamo o memoriji

- Memorija je **najveći izazov** modernih arhitektura — brzo računanje ne vredi ako se podaci ne mogu dovoljno brzo dopremiti.
- Brze memorije su skupe → uvodi se **hijerarhijski dizajn memorije**.
- Brzina se oslanja na **lokalnost podataka**:
  - **temporalna** — ako je nešto nedavno korišćeno, biće uskoro opet (keširanje)
  - **prostorna** — ako je nešto korišćeno, biti će uskoro traženi i susedni podaci (keš linije, coalescing)

## 2. Coalescing — spajanje pristupa globalnoj memoriji

Niti se izvršavaju u **warpovima od 32** — sve niti warpa vrše istu instrukciju u istom trenutku.

**Dobar obrazac** — susedne niti adresiraju susedne elemente:

```c
__global__ void good_kernel(float *x)
{
    int tid = threadIdx.x + blockDim.x * blockIdx.x;
    x[tid] = threadIdx.x;          // niti 0..31 -> x[0..31]
}
```

→ 32 niti warpa pogode uzastopne adrese; ako je `x[0]` poravnato (aligned) sa početkom keš linije, `x[0]–x[31]` su u istoj liniji → **jedan "coalesced" prenos** → savršena prostorna lokalnost.

**Loš obrazac** — "strided" pristup:

```c
__global__ void bad_kernel(float *x)
{
    int tid = threadIdx.x + blockDim.x * blockIdx.x;
    x[1000 * tid] = threadIdx.x;   // niti 0,1,2... -> x[0], x[1000], x[2000]...
}
```

→ svaka nit warpa pogađa **drugačiju keš liniju** → 32 odvoјena prenosa → loše performanse.

> Ovo je konkretno značenje rečenice iz zadataka: *"obratite pažnju na optimizaciju pristupa memoriji"*.

## 3. Globalni nizovi

- Čuvaju se u "velikoj" (globalnoj) memoriji uređaja, **alocira ih host** (`cudaMalloc`).
- Pokazivače čuva host i prosleđuje ih kernelima; postoje dok ih host ne oslobodi (`cudaFree`).
- **Zlatno pravilo**: pošto se blokovi izvršavaju u **proizvoljnom redosledu**, ako jedan blok modifikuje element niza, **nijedan drugi blok ne treba da čita ni modifikuje taj isti element** (u suprotnom — neodređen rezultat).

## 4. Globalne promenljive (`__device__`)

```c
__device__ int reduction_lock = 0;   // globalna promenljiva NA GPU-u

__global__ void kernel_1(...) { ... }
__global__ void kernel_2(...) { ... }
```

- `__device__` prefiks (globalni scope u fajlu sa kernelima) → promenljiva živi na GPU-u, ne na CPU-u.
- Može **bilo koji kernel** da je čita i menja; **životni vek = životni vek aplikacije**.
- Host joj pristupa preko `cudaMemcpyToSymbol` / `cudaMemcpyFromSymbol` (ili `cudaMemcpy` + `cudaGetSymbolAddress`).

## 5. Konstante (`__constant__`)

```c
__constant__ float A[9];   // inicijalizuje HOST, kerneli samo čitaju
```

- Kvalifikator `__constant__`, globalni scope u fajlu sa kernelima.
- **Kerneli ne mogu da ih modifikuju** — samo host (isti `cudaMemcpyToSymbol` mehanizam).
- **Samo 64KB** konstantne memorije, ali **svaki SM ima keš 8–10KB**.
- Ključna performansa: **kad sve niti čitaju istu konstantu → brzina čitanja kao iz registara** (broadcast). Ne zauzimaju registre → manje registara po niti → više niti staje na SM.
- Razlikovati od **compile-time konstanti** (`#define PI 3.1415926f`) — one se ugrađuju u kod i ne zauzimaju ništa.
- Sufiks `f` (jednostruka preciznost) bitan jer je u C/C++ `single * double = double` — bespotrebno dupla preciznost.

## 6. Registri

- Podrazumevano se **individualne promenljive kernela smeštaju u registre** — najbrža memorija.
- Primer (Laplasov operator — tipičan obrazac za rad sa matricom!):

```c
__global__ void lap(int I, int J, float *u1, float *u2)
{
    int i = threadIdx.x + blockIdx.x * blockDim.x;
    int j = threadIdx.y + blockIdx.y * blockDim.y;   // 2D indeksiranje!
    int id = i + j * I;                              // 2D -> 1D konverzija
    if (i == 0 || i == I-1 || j == 0 || j == J-1)
        u2[id] = u1[id];                             // ivica ostaje ista
    else
        u2[id] = 0.25f * (u1[id-1] + u1[id+1] + u1[id-I] + u1[id+I]); // susedi
}
```

Ograničenja (trade-off "fat" vs "thin" niti):

| Resurs | Vrednost |
| --- | --- |
| Registara po SM | 64K 32-bitnih |
| Max registara po niti | 255 |
| Max niti po SM | 2048 (po bloku max 1024) |
| Max registara po niti za 2048 niti | 32 |
| Max niti ako nit traži 255 registara | ~256 |

→ **Više registara po niti = manje niti staje na SM** (fat niti) i obrnuto.

- Ako zatreba više registara nego što ih ima → prelivanje ("spill") prvo u **L1 keš**, pa u **lokalnu memoriju uređaja** — u svakom slučaju nastaje **latenca**.

## 7. Lokalni nizovi

```c
__global__ void lap(float *u)
{
    float ut[3];   // mali lokalni niz
    ...
}
```

- Svaka nit ima **svoјu privatnu kopiju** (zato "lokalni").
- U jednostavnim slučajevima kompajler niz **konvertuje u skalare i drži u registrima** (`ut0`, `ut1`, `ut2`).
- U komplikovanijim (dinamički indeksiran niz) → ide u **lokalnu memoriju uređaja**, koja se kešira u **L1 (48kB ≈ 12k 32-bitnih promenljivih ≈ 12 po niti pri 1024 niti)** — često nikad ne izađe iz L1, ali nije zagarantovano brzo kao registri.

## 8. Deljena memorija (`__shared__`) — najvažnija novina Termina 2

```c
__shared__ int x_dim;        // skalarna
__shared__ float x[128];     // niz — vidljivo SVIM nitima u bloku
```

- Deljena **između svih niti u jednom bloku** (i samo njih — drugi blokovi je ne vide).
- Namena:
  - **komunikacija između niti** unutar bloka,
  - **re-use podataka** (učita se jednom iz globalne, koristi više puta),
  - alternativa lokalnim nizovima u memoriji uređaja.
- Nalazi se **na SM** — brza je skoro kao registri.

### `__syncthreads()` — barijera

- Ako blok ima više warpa, **nije definisano** kad koji warp kreće/stiže.
- Zato je skoro **uvek potrebna sinhronizacija** oko deljene memorije:

```c
x[threadIdx.x] = global_in[tid];   // 1. sve niti upisuju u deljivu memoriju
__syncthreads();                   // 2. barijera — svi stigli do ovde
float v = x[nekiDrugi];            // 3. tek sad je bezbedno čitati tudje upise
```

> **Nit ne sme čitati tuđe upise u deljivu memoriju pre `__syncthreads()`** — klasik greška na ispitu.

- **Dinamička deljiva memorija**: veličina se specificira kao **treći (opcion) argument kernel poziva**:

```c
extern __shared__ float x[];                        // u kernelu — bez veličine
kernel<<<blocks, threads, shared_bytes>>>(args);    // veličina pri pozivu
```

## 9. Read-only nizovi (`const __restrict__`)

```c
__global__ void kernel(const float * __restrict__ a, ...)
```

- Za nizove koje kernel **ne menja**, a **različite niti čitaju različite elemente** (nije konstanta — tu sve čitaju isto).
- Nagoveštaj kompajleru da može koristiti posebne read-only putanje na hardveru → bolje performanse.

## 10. Tabela kvalifikatora promenljivih (ZA NAPAMET)

| Deklaracija | Memorija | Opseg | Životni vek |
| --- | --- | --- | --- |
| automatska (bez kvalifikatora) | registar (najčešće) | nit | nit |
| `__device__ __shared__ int x;` | deljena | **blok** | **blok** |
| `__device__ int x;` | globalna | **grid** | **aplikacija** |
| `__device__ __constant__ int x;` | konstantna | **grid** | **aplikacija** |

Napomene:

- Pokazivači u kernelu mogu pokazivati samo na objekte iz **globalne memorije** (host-alocirane prosleđene kernelu, ili statički deklarisane na uređaju: `float *ptr = &globalVar;`).
- Kvalifikator `__device__` je **opcion** kad su navedeni `__shared__` ili `__constant__`.

## 11. Hijerarhija memorije (od najsporije/najveće ka najbržoj/najmanjoj)

```text
Globalna memorija (GB)          — spora, svi blokovi je vide
  └─ Lokalna memorija           — "spill" registara, privatna po niti (keširana u L1)
  └─ Konstantna memorija (64KB) + keš po SM (8-10KB)
  └─ Deljena memorija (kB)      — po bloku, na SM
      └─ Registri               — po niti, najbrži
```
