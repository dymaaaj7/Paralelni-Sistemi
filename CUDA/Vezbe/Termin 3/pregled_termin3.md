# CUDA — Termin 3: Adresiranje niti i transponovanje matrica (pregled za ispit)

> Obuhvaćeno: prezentacija `cs_CUDA_III_1.2.pdf` slajdovi 94–103.
> (Slajdovi 89–93 i 104–107 — paralelna memorijska arhitektura — obrađuju se kasnije, uz bank konflikte.)

---

## 1. Konfiguracija kernela sa `dim3`

Dimenzije grida i bloka ne moraju biti obični brojevi — mogu biti tip `dim3`, tj. **trodimenzionalni vektor**:

```c
dim3 gridDef(100, 1, 1);     // grid od 100 blokova
dim3 blockDef(256, 1, 1);    // blok od 256 niti
kernel<<<gridDef, blockDef>>>(args);
```

Nekorišćene dimenzije se postave na 1. Pošto grid i blok mogu biti 1D, 2D ili 3D, lako se **prilagode obliku podataka** — niz je prirodno 1D, slika/matrica 2D.

## 2. Adresiranje niti — 1D i 2D

**1D** — za nizove, poznato iz termina 1:

```c
int i = blockIdx.x * blockDim.x + threadIdx.x;
odata[i] = func(idata[i]);
```

**2D** — za matrice. Nit se mapira na koordinatu ćelije, pa se koordinate slobode u linearni indeks:

```c
int x = blockIdx.x * blockDim.x + threadIdx.x;   // kolona
int y = blockIdx.y * blockDim.y + threadIdx.y;   // vrsta
int i = y * pitch + x;                           // 2D -> 1D
odata[i] = func(idata[i]);
```

- `pitch` je broj elemenata u vrsti — korak koji "premošćuje" jednu vrstu matrice.
- Isti `x` i `y` se računaju i na nivou bloka i na nivou niti — uvek ista forma: `indeks_bloka * dimenzija + indeks_niti`.
- **Ovo je standardni obrazac za sve zadatke sa matricama**: jedna nit = jedna ćelija. Susedi ćelije su onda trivijalni: `i ± 1` (levo/desno), `i ± pitch` (gore/dole), dijagonale kombinacijom.

## 3. Motivacioni primer: transponovanje matrice

Transponovana matrica menja vrste i kolone: element na poziciji `(x, y)` ulazne ide na `(y, x)` izlazne. Izgleda bezazleno, ali je idealan primer **zato što obrazac čitanja i obrazac upisa ne mogu oba biti "prirodni"**.

**Naivno rešenje** — svaka nit pročita svoj element i upiše ga na transponovanu poziciju:

```c
int index_in  = xIndex + width * yIndex;     // gde element JESTE
int index_out = yIndex + height * xIndex;    // gde element IDE
odata[index_out] = idata[index_in];
```

Provera granica (`xIndex < width && yIndex < height`) obavezna — ivice matrice.

**Problem:** uzastopne niti čitaju uzastopne elemente ulaza — **coalesced čitanje** ✅.
Ali pišu na adrese razmaknute za `height` — nit 0 piše `odata[0]`, nit 1 `odata[height]`, nit 2 `odata[2*height]`... → "strided" upis: svaka nit warpa vuče posebnu keš liniju ❌.

Transponovanje je arhetip: **kad god se obrazac podataka "okrene", jedan od dva pristupa memoriji gubi coalescing.**

## 4. Rešenje: deljiva memorija kao međuskladište

Ideja: između globalne memorije za čitanje i globalne za pisanje ubaci se **deljiva memorija bloka**, u kojoj se obrazac smе slobodno promeni — jer je ona brza i nema keš linija:

1. Matrica se deli na **tajlove (tiles) 32×32** — svaki tajl obrađuje jedan blok niti.
2. **Faza 1**: blok učita svoj tajl iz globalne memorije u deljivu — po vrstama, coalesced ✅.
3. `__syncthreads()` — svi moraju završiti učitavanje.
4. **Faza 2**: niti čitaju iz deljive memorije **transponovano** i upisuju u globalnu — sada po vrstama izlazne matrice, coalesced ✅.

```c
#define BLOCK_DIM 32

__global__ void transpose(float *odata, float *idata, int width, int height)
{
    __shared__ float block[BLOCK_DIM][BLOCK_DIM];

    // faza 1: učitaj tajl (coalesced čitanje)
    int xIndex = blockIdx.x * BLOCK_DIM + threadIdx.x;
    int yIndex = blockIdx.y * BLOCK_DIM + threadIdx.y;
    if ((xIndex < width) && (yIndex < height))
        block[threadIdx.y][threadIdx.x] = idata[yIndex * width + xIndex];

    __syncthreads();

    // faza 2: upiši transponovano (coalesced upis)
    xIndex = blockIdx.y * BLOCK_DIM + threadIdx.x;   // blok-indeksi se NAMERNO zamene!
    yIndex = blockIdx.x * BLOCK_DIM + threadIdx.y;
    if ((xIndex < height) && (yIndex < width))
        odata[yIndex * height + xIndex] = block[threadIdx.x][threadIdx.y];  // [x][y]!
}
```

Dva trika u kodu koje treba umeti objasniti:

- **`block[threadIdx.x][threadIdx.y]`** u fazi 2 — indeksi su zamеnljeni u odnosu na fazu 1, i upravo ta zamena *jeste* transponovanje.
- **Zamena `blockIdx.x` i `blockIdx.y`** — tajl na poziciji (bx, by) ulazne matrice postaje tajl (by, bx) izlazne (jer se dimenzije menjaju mestima).
  