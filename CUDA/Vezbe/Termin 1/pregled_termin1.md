# CUDA — Termin 1 (pregled za ispit)

> Obuhvaćeno: prezentacija `cs_CUDA_III_1.2.pdf` slajdovi 1–68 + primere 1–3.
> Sledi Termin 2: deljena memorija, `__syncthreads()`, paralelna redukcija, atomske operacije.

---

## 1. Šta je CUDA

- **CUDA (Compute Unified Device Architecture)** — arhitektura za opštenamensko izračunavanje na NVIDIA GPU-ovima (serija 8000 i novije), sa C/C++ jezikom i API-jem.
- **CPU vs GPU**: CPU je orijentisan ka *kontroli toka* (keš, predikcija grananja), GPU ka *obradi podataka* — ogroman broj jednostavnih jezgara koja vrše istu operaciju nad mnogo podataka.
- GPU je **koprocesor** (*device*) u odnosu na CPU (*host*): izvršava računski intenzivan deo aplikacije, ima svoju DRAM.
- GPU niti su **lake (lightweight)** — stvaranje niti je jeftino, ali GPU treba **hiljade niti** za punu efikasnost (multi-core CPU-u treba samo nekoliko).

## 2. Prevođenje (nvcc)

- Izvorni kod sa CUDA ekstenzijama mora se prevoditi **nvcc** kompajlerom (compiler driver — poziva cudacc, g++...).
- Izlazi:
  - **CPU kod** (host deo) — prevodi standardni kompajler,
  - **PTX** (Parallel Thread eXecution) — međukod za GPU.
- Program linkuje **cudart** (runtime) i **cuda** (core) biblioteke.

## 3. Hardverski i softverski pogled

Hardver:

- **Device (GPU)** = skup streaming multiprocesora (**SM**)
- **SM** = skup skalarnih procesora (**SP**) + deljiva memorija

Softver:

- **Kernel** = program koji se izvršava na GPU
- **Grid** = skup blokova niti koji izvršavaju kernel
- **Blok niti** = grupa niti koja komunicira preko deljive memorije

Preslikavanje HW → SW:

| HW | SW |
| --- | --- |
| GPU čip | Grid |
| SM | Blok (nikad se ne deli između SM) |
| SP | Nit |

Bitna svojstva izvršavanja:

- Niti jednog bloka se izvršavaju **konkurentno na jednom SM**; više blokova može istovremeno na jednom SM.
- Kako se blokovi završavaju, novi se pokreću na oslobođenim SM — **nemoguće je računati na redosled izvršavanja blokova** (odatle transparentna skalabilnost).
- Niti iz **različitih blokova ne mogu da sarađuju**.
- Nema predikcije grananja ni spekulativnog izvršavanja.
- Model izvršavanja: **SIMT** (Single Instruction Multiple Threads) — sve niti izvršavaju isti kernel-kod, svaka sa svojim indeksom i podacima.

## 4. Struktura CUDA programa (host strana)

Uvek isti tok (šablon za sve zadatke):

```c
// 1. alokacija na GPU
cudaMalloc((void**)&dev_a, N * sizeof(int));
// 2. kopiranje podataka na GPU
cudaMemcpy(dev_a, a, N * sizeof(int), cudaMemcpyHostToDevice);
// 3. pokretanje kernela
kernel<<<gridDim, blockDim>>>(dev_a, ...);
// 4. kopiranje rezultata nazad
cudaMemcpy(c, dev_c, N * sizeof(int), cudaMemcpyDeviceToHost);
// 5. oslobađanje
cudaFree(dev_a);
```

Pozivi:

- `cudaMalloc((void**)&ptr, nbytes)` — alokacija u globalnoj memoriji uređaja
- `cudaFree(ptr)` — oslobađanje
- `cudaMemcpy(dst, src, nbytes, tip)` — tipovi transfera:
  - `cudaMemcpyHostToHost`, `cudaMemcpyHostToDevice`, `cudaMemcpyDeviceToHost`, `cudaMemcpyDeviceToDevice`
- **`cudaMemcpy` je sinhron** (čeka kraj kopiranja), **kernel poziv je asinhron** (kontrola se odmah vraća CPU-u) — zato kopiranje rezultata izmemđu kernela i čitanja posluži i kao "sinkronizacija".
- `cudaGetDeviceProperties` / `cudaChooseDevice` / `cudaSetDevice` — informacije o uređaju (broj SM, maxThreadsPerBlock, maxGridSize...) i izbor uređaja.

## 5. Kvalifikatori funkcija

| Kvalifikator | Izvršava se na | Poziva se sa |
| --- | --- | --- |
| `__device__` | uređaj | uređaj |
| `__global__` | uređaj | **host** (iz `<<<>>>` poziva) |
| `__host__` | host | host |

Pravila i ograničenja:

- Kernel (`__global__`) **mora biti `void`**; parametri su skalari (po vrednosti) i pokazivači na podatke na uređaju.
- `__device__` funkcijama se ne može uzeti adresa; najčešće su inline.
- Na uređaju: ograničena rekurzija, **nema statičkih promenljivih** unutar funkcije, **nema varijabilnog broja argumenata** (nema `printf` u klasičnom obliku).

## 6. Poziv kernela i indeksiranje niti

```c
kernel<<<gridDim, blockDim>>>(args);
```

- `gridDim` — broj blokova u gridu; `blockDim` — broj niti u bloku (opciona još 2 parametra: deljiva memorija, streamovi).
- Grid i blok mogu biti 1D, 2D ili 3D (dim3) — korisno za matrice/slike.

**Ugrađene promenljive** (vidljive u kernelu):

- `gridDim` — dimenzije grida (broj blokova)
- `blockDim` — dimenzije bloka (broj niti po dimenziji)
- `blockIdx` — indeks bloka u gridu
- `threadIdx` — indeks niti u bloku
- `warpSize` — trenutno uvek 32

**Tri načina mapiranja niti na podatke** (kroz sabiranje vektora, primer 2 i 2_v2):

```c
// a) N blokova po 1 nit      add<<<N, 1>>>(...)
int tid = blockIdx.x;

// b) 1 blok sa N niti        add<<<1, N>>>(...)
int tid = threadIdx.x;

// c) kombinovano (opšti slučaj)
int tid = threadIdx.x + blockIdx.x * blockDim.x;
if (tid < N) c[tid] = a[tid] + b[tid];
// poziv: add<<<(N + 127) / 128, 128>>>(...)
```

**Grid-stride loop** — za nizove veće od ukupnog broja niti:

```c
int tid = threadIdx.x + blockIdx.x * blockDim.x;
while (tid < N) {
    c[tid] = a[tid] + b[tid];
    tid += blockDim.x * gridDim.x;   // analogija sa: tid += BROJ_CPUa
}
```

Ograničenja hardvera:

- max **65535 blokova** po dimenziji grida,
- max **1024 niti po bloku**.

**Ciklična distribucija** (primer 3 — prebrojavanje šestica): nit `t` obrađuje elemente `i * BLOCKSIZE + t` za `i = 0..SIZE/BLOCKSIZE-1`:

```c
__global__ void compute(int *d_in, int *d_out) {
    d_out[threadIdx.x] = 0;
    for (int i = 0; i < SIZE / BLOCKSIZE; i++) {
        int val = d_in[i * BLOCKSIZE + threadIdx.x];
        d_out[threadIdx.x] += compare(val, 6);   // device funkcija
    }
}
```

## 7. Pisanje kernela — pravila

- Kernel se piše **iz ugla jedne niti** (kao `rank` u MPIju, ne kao pragme u OpenMP-u).
- Sve lokalne promenljive su **privatne za nit**.
- Svaka operacija nad podacima u memoriji uređaja zahteva prenos u/iz registara — **bolje je snimiti vrednost u lokalnu registarsku promenljivu** i raditi nad njom.
- Nit koristi svoj indeks da odluči **nad kojim podacima radi** (`if (tid < n)` obavezno kada pokrenemo više niti nego što ima elemenata).
- Na hostu se **konačni rezultat kombinuje** iz parcijalnih rezultata niti (npr. sabiranje `out_array` po bloku) — za to se u Terminalu 2 uvodi prava paralelna redukcija.

## 8. Tipičan ispitni zadatak (struktura rešenja)

Svi zadaci sa blanketa prate obrazac iz primerа 3 (`outer_compute`):

```c
__device__ int pomocna(...) { /* logika elementa */ }

__global__ void kernel(int *d_in, int *d_out, int n) {
    int tid = threadIdx.x + blockIdx.x * blockDim.x;
    if (tid < n) { /* obrada jednog elementa, grananja po uslovu */ }
}

__host__ void spoljasnja(int *h_in, int *h_out, int n) {
    int *d_in, *d_out;
    cudaMalloc((void**)&d_in,  n * sizeof(int));
    cudaMalloc((void**)&d_out, n * sizeof(int));
    cudaMemcpy(d_in, h_in, n * sizeof(int), cudaMemcpyHostToDevice);
    kernel<<<(n + BLOCK - 1) / BLOCK, BLOCK>>>(d_in, d_out, n);
    cudaMemcpy(h_out, d_out, n * sizeof(int), cudaMemcpyDeviceToHost);
    cudaFree(d_in); cudaFree(d_out);
}

int main(void) { /* inicijalizacija, poziv, kombinovanje rezultata, ispis */ }
```

Obrazci koji se ponavljaju u zadacima:

- **element-po-element + grananje** (`if` u kernelu): obrada cena, senzora...
- **susedi u nizu/matrici** (lokalni maksimum, prag): EKG, detekcija požara, seizmički signal
- **klizni prozor** (srednja vrednosti širine m): filtriranje signala
- **prebrojavanje/zbir/max** — do sada parcijalni rezultati po nitima + finalna petlja na hostu; prava redukcija ide u Terminu 2
- **proizvoljna veličina ulaza**: `gridDim = (n + BLOCK - 1) / BLOCK` + `if (tid < n)` (traži skoro svaki zadatak!)

## 9. Brzi pregled — pitanja za samoproveru

1. Koja je razlika između `__global__`, `__host__` i `__device__`? Ko koga poziva?
2. Zašto `cudaMemcpy` posle kernela "čeka" kraj kernela, a host nastavlja odmah posle `<<<>>>` poziva?
3. Šta znače `gridDim`, `blockDim`, `blockIdx`, `threadIdx`? Kako se iz njih dobija linearni indeks niti?
4. Koliko maksimalno blokova u grdu, a niti u bloku? Kako sabrati vektor od 10 miliona elemenata?
5. Zašto blokovi ne mogu da sarađuju, a niti unutar bloka mogu?
6. Zašto se u `add<<<(N+127)/128, 128>>>` dodaje +127? (zaokruživanje naviše — broj blokova da sve niti budu pokrivene)
7. Šta je ciklična distribucija podataka i kada se koristi?
8. Koja su ograničenja funkcija na uređaju (rekurzija, static, varargs)?

---

## Reference u ovom direktorijumu

| Fajl | Šta pokazuje |
| --- | --- |
| `primer1.cu` | minimalni kernel `add(2,7)` — alokacija, poziv, kopiranje, free |
| `primer2.cu` | sabiranje vektora, `<<<N,1>>>` + `blockIdx.x` |
| `primer2_v2.cu` | sabiranje vektora, `<<<1,N>>>` + `threadIdx.x` |
| `primer3.cu` | prebrojavanje šestica: `__host__` + `__global__` + `__device__`, ciklična distribucija |
