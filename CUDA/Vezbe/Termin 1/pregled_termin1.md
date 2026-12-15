<!-- markdownlint-disable MD033 -->
# CUDA — Termin 1: osnove (materijal za učenje)

> Obuhvata: `cs_CUDA_III_1.2.pdf` slajdove 1–68 i primere 1–3.
>
> Kako učiti: čitaj redom, posle svakog dela odgovori na pitanje **pre** nego što otvoriš odgovor.

---

## 1. Osnovna ideja

CPU i GPU rade isti posao na različit način:

```text
CPU:  jedan radnik prolazi kroz niz od 1000 elemenata, jedan po jedan  (for petlja)
GPU:  1000 radnika, svaki uzme po JEDAN element, svi rade istovremeno
```

Svaki "radnik" je jedna **nit**. Funkcija koju niti izvršavaju zove se **kernel**.

**Kernel se piše iz ugla JEDNE niti**: nit se pita "koji sam ja element?", obradi samo njega i to je sve.
Isti princip kao `rank` u MPI-ju.

---

## 2. CPU i GPU imaju odvojene memorije

- **Host** = CPU + RAM (tu se izvršava `main`)
- **Device** = GPU + njegova memorija

GPU **ne vidi** nizove sa CPU-a i obrnuto. Zato za svaki niz postoji **par**:

```c
float x[1000];   // niz na CPU
float *d_x;      // pokazivač na niz na GPU  ("d_" = device, konvencija)
```

⚠️ Kernelu se uvek daje `d_x`, **nikad** `x`. Adresa `x` važi samo u memoriji CPU-a — za GPU je to
nevažeća adresa, pa kernel pukne ili radi sa smećem. Kompajler te **neće upozoriti**.

<details><summary>❓ Šta se desi ako kernelu prosledim <code>x</code> umesto <code>d_x</code>?</summary>

GPU čita/piše na toj adresi u **svojoj** memoriji, gde tvog niza nema → pogrešni rezultati ili pad
programa, bez greške pri kompajliranju.
</details>

---

## 3. Rad sa GPU memorijom: `cudaMalloc`, `cudaMemcpy`, `cudaFree`

```c
float *d_x;
cudaMalloc((void**)&d_x, n * sizeof(float));                    // rezerviši mesto na GPU
cudaMemcpy(d_x, x, n * sizeof(float), cudaMemcpyHostToDevice);  // CPU → GPU
...
cudaMemcpy(x, d_x, n * sizeof(float), cudaMemcpyDeviceToHost);  // GPU → CPU
cudaFree(d_x);                                                  // oslobodi
```

- `cudaMalloc((void**)&d_x, bajtovi)` — `&d_x` jer funkcija **upisuje adresu** u tvoj pokazivač;
  `(void**)` se uvek piše isto.
- `cudaMemcpy(KUDA, ODAKLE, bajtovi, smer)` — **prvo ono u šta upisuješ**, kao `memcpy`.
- Veličina je uvek u **bajtovima**: `n * sizeof(tip)`.
- Ime niza je već adresa: piše se `x`, ne `&x`.

Koji niz šta traži:

| Niz je… | `cudaMalloc` | kopiranje **na** GPU | kopiranje **sa** GPU |
| --- | --- | --- | --- |
| ulaz | ✅ | ✅ | ❌ |
| izlaz | ✅ | ❌ (kernel upiše svaki element) | ✅ |

⚠️ Ovo važi samo ako kernel upisuje **svaki** element izlaza. Ako upisuje samo neke (npr. `B[i] = 1` samo kad je
`A[i] > 10`), ostali ostaju smeće — tada kernel mora da upiše i `else B[i] = 0;`.
`cudaMalloc` **ne** postavlja memoriju na nulu.

<details><summary>❓ Za <code>B[i] = A[i] * 2</code>: koliko malloc-a, kopiranja na GPU i sa GPU?</summary>

2 malloc-a (`d_a`, `d_b`), 1 kopiranje na GPU (`A`), 1 kopiranje sa GPU (`B`).
Mesto se rezerviše i za izlaz — kernel mora negde da upiše rezultat.
</details>

---

## 4. Kernel i njegov poziv

```c
__global__ void kvadriraj(float *d_x, int n)
{
    // kod koji izvršava SVAKA nit
}

kvadriraj<<<4, 256>>>(d_x, n);   // 4 bloka × 256 niti = 1024 niti
//          │   └── broj niti u bloku
//          └────── broj blokova
```

- `__global__` = kernel: izvršava se na GPU, poziva se sa CPU.
- Mora biti **`void`** — rezultat se **upisuje u niz**, ne vraća se `return`-om.
- Nizovi se prosleđuju kao `d_` pokazivači, obični brojevi (`n`, prag…) direktno.
- U kernelu **nema petlje kroz niz** — petlja je "rasparčana" na niti.

Kvalifikatori funkcija:

| | Izvršava se na | Poziva se sa |
| --- | --- | --- |
| `__global__` | GPU | CPU (`<<< >>>`) — kernel |
| `__device__` | GPU | GPU — pomoćna funkcija za kernel |
| `__host__` | CPU | CPU — obična funkcija (oznaka nije obavezna) |

**Asinhronost:** posle `<<< >>>` CPU odmah nastavlja dalje. Ne treba ništa posebno čekati —
sledeći `cudaMemcpy` sam sačeka da kernel završi.

<details><summary>❓ Koliko niti pokreće <code>kernel&lt;&lt;&lt;4, 8&gt;&gt;&gt;</code>?</summary>

4 × 8 = **32** niti.
</details>

---

## 5. Koji sam ja element — indeksiranje

Svaka nit ima ugrađene promenljive (ne deklarišu se):

| Promenljiva | Značenje |
| --- | --- |
| `threadIdx.x` | pozicija niti **unutar svog bloka** (kreće od 0 u svakom bloku) |
| `blockIdx.x` | redni broj bloka |
| `blockDim.x` | broj niti u jednom bloku (drugi broj iz `<<< , >>>`) |
| `gridDim.x` | broj blokova (prvi broj iz `<<< , >>>`) |

`threadIdx.x` se ponavlja u svakom bloku, pa nije jedinstven. Jedinstveni indeks:

```c
int i = blockIdx.x * blockDim.x + threadIdx.x;
```

Za `<<<4, 8>>>`:

```text
blok 0:  threadIdx  0  1  2  3  4  5  6  7
         i          0  1  2  3  4  5  6  7
blok 1:  threadIdx  0  1  2  3  4  5  6  7
         i          8  9 10 11 12 13 14 15
blok 2:  threadIdx  0  1  2  3  4  5  6  7
         i         16 17 18 19 20 21 22 23
blok 3:  threadIdx  0  1  2  3  4  5  6  7
         i         24 25 26 27 28 29 30 31
```

Kako se do formule stiglo (primeri u folderu):

| Fajl | Poziv | Indeks | Problem |
| --- | --- | --- | --- |
| `primer2.cu` | `<<<N, 1>>>` | `blockIdx.x` | po 1 nit u bloku — rasipanje |
| `primer2_v2.cu` | `<<<1, N>>>` | `threadIdx.x` | blok ima najviše **1024 niti** |
| — | `<<<(N+T-1)/T, T>>>` | formula iznad | ✅ opšti slučaj — ovo se koristi |

<details><summary>❓ <code>&lt;&lt;&lt;4, 8&gt;&gt;&gt;</code>, nit sa <code>threadIdx.x = 5</code> u bloku <code>blockIdx.x = 2</code> — koliko je <code>i</code>?</summary>

`i = 2 * 8 + 5 = 21`
</details>

---

## 6. Niz proizvoljne dužine — traži ga skoro svaki blanket

Za `n = 1000` i 256 niti po bloku: `1000 / 256 = 3` u celim brojevima (decimale se **odsecaju**) →
768 niti → elementi 768–999 **ostanu neobrađeni**. Treba deljenje **zaokruženo naviše**:

```c
int blokova = (n + T - 1) / T;          // (1000 + 255) / 256 = 4
kernel<<<blokova, T>>>(d_x, n);
```

| n | `n / 256` | `(n + 255) / 256` |
| --- | --- | --- |
| 1000 | 3 ❌ | 4 ✅ |
| 1024 | 4 ✅ | 4 ✅ (`-1` sprečava blok viška kad se deli tačno) |
| 1025 | 4 ❌ | 5 ✅ |

Sad postoji **višak niti** (4 × 256 = 1024, a niz ima 1000). Bez zaštite bi niti 1000–1023
**pisale van niza** — često bez ikakve greške, dok ne pukne na drugom `n`. Zato:

```c
__global__ void kvadriraj(float *d_x, int n)
{
    int i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i < n)                           // niti viška ne rade ništa
        d_x[i] = d_x[i] * d_x[i];
}
```

**Formula sa zaokruživanjem i `if (i < n)` idu UVEK zajedno** — formula daje dovoljno niti, `if` gasi višak.
Kad blanket kaže *"omogućiti pozivanje kernela za nizove proizvoljne veličine"* — to je ovo.

<details><summary>❓ n = 1000, 256 niti po bloku: koliko blokova i koliko niti viška?</summary>

`(1000 + 255) / 256 = 4` bloka → 1024 niti → **24 viška**, njih zaustavi `if (i < n)`.
</details>

---

## 7. Jedna nit — više elemenata (grid-stride petlja i primer 3)

Alternativa: pokreneš **fiksan** broj niti, a svaka obradi više elemenata, skačući za ukupan broj niti:

```c
__global__ void kvadriraj(float *d_x, int n)
{
    int i = blockIdx.x * blockDim.x + threadIdx.x;
    while (i < n) {
        d_x[i] = d_x[i] * d_x[i];
        i += blockDim.x * gridDim.x;     // ukupan broj niti u gridu
    }
}
// kvadriraj<<<128, 256>>>(d_x, n);  — radi za bilo koje n
```

Isto kao CPU varijanta sa više procesora: `tid += BROJ_CPU`. Oba pristupa (§6 i ovaj) su tačna.

**`primer3.cu` — prebrojavanje šestica** je ista ideja sa jednim blokom od 4 niti i nizom od 16 elemenata
("ciklična distribucija"):

```text
nit 0 gleda elemente  0, 4,  8, 12
nit 1 gleda elemente  1, 5,  9, 13
nit 2 gleda elemente  2, 6, 10, 14
nit 3 gleda elemente  3, 7, 11, 15
```

```c
// skraćena verzija koda iz primer3.cu
__device__ int compare(int a, int b) { return a == b; }    // pomoćna funkcija na GPU (1 ako su jednaki)

__global__ void compute(int *d_in, int *d_out)
{
    d_out[threadIdx.x] = 0;
    for (int i = 0; i < SIZE / BLOCKSIZE; i++)
        d_out[threadIdx.x] += compare(d_in[i * BLOCKSIZE + threadIdx.x], 6);
}
```

Svaka nit izbroji šestice u **svom** delu i upiše u `d_out[threadIdx.x]`; **CPU na kraju sabere** 4 broja.

---

## 8. Najčešće greške — proveri pre predaje

- [ ] kernelu prosleđen host niz (`x`) umesto `d_x`
- [ ] obrnut redosled u `cudaMemcpy` (prvo **KUDA**, pa odakle) ili pogrešan smer
- [ ] veličina u elementima umesto u bajtovima (`n` umesto `n * sizeof(tip)`)
- [ ] pogrešan tip pokazivača (`int *d_x` za `float` niz)
- [ ] zaboravljen `cudaMalloc` za izlazni niz
- [ ] kernel upisuje samo neke elemente izlaza (fali `else ... = 0`), a ostali ostanu smeće
- [ ] `n / T` umesto `(n + T - 1) / T`
- [ ] nedostaje `if (i < n)` u kernelu, ili kernel ne dobija `n`
- [ ] kernel nije `void` / pokušava `return` rezultata

---

## 9. Pitanja za ponavljanje

<details><summary>1. Zašto postoje dva pokazivača za isti niz (<code>x</code> i <code>d_x</code>)?</summary>

CPU i GPU imaju odvojene memorije; `x` je adresa u RAM-u, `d_x` adresa u memoriji GPU-a.
</details>

<details><summary>2. Šta je razlika između <code>__global__</code>, <code>__device__</code> i <code>__host__</code>?</summary>

`__global__` — kernel, radi na GPU, poziva ga CPU. `__device__` — radi na GPU, poziva ga kod sa GPU.
`__host__` — obična CPU funkcija.
</details>

<details><summary>3. Zašto ne moram da čekam kraj kernela pre <code>cudaMemcpy</code>?</summary>

Kernel je asinhron (CPU ide dalje), ali `cudaMemcpy` sam sačeka da se prethodni CUDA pozivi završe.
</details>

<details><summary>4. Kako se dobija globalni indeks niti i zašto ne valja samo <code>threadIdx.x</code>?</summary>

`i = blockIdx.x * blockDim.x + threadIdx.x`. `threadIdx.x` kreće od 0 u svakom bloku, pa se ponavlja.
</details>

<details><summary>5. Zašto <code>(n + T - 1) / T</code> a ne <code>n / T</code>?</summary>

Celobrojno deljenje odseca decimale → premalo blokova → kraj niza neobrađen. Formula zaokružuje naviše.
</details>

<details><summary>6. Šta radi <code>if (i &lt; n)</code> i šta bi bilo bez njega?</summary>

Gasi niti viška. Bez njega one čitaju/pišu van niza i kvare memoriju.
</details>

<details><summary>7. Koja su ograničenja broja niti/blokova i kako obraditi ogroman niz?</summary>

Najviše 1024 niti po bloku. Broj blokova je ograničen (na slajdu piše 65535, današnje kartice
dozvoljavaju mnogo više). Za ogroman niz: više blokova + `if (i < n)`, ili grid-stride petlja.
</details>

---

## Fajlovi u ovom folderu

| Fajl | Šta pokazuje |
| --- | --- |
| `primer1.cu` | minimalni kernel `add(2, 7)` — alokacija, poziv, kopiranje nazad, free |
| `primer2.cu` | sabiranje vektora, `<<<N, 1>>>` + `blockIdx.x` |
| `primer2_v2.cu` | sabiranje vektora, `<<<1, N>>>` + `threadIdx.x` |
| `primer3.cu` | prebrojavanje šestica: `__host__` + `__global__` + `__device__`, ciklična distribucija |
| `vezba_1.cu` | ✏️ vežba — kvadrat razlike dva niza, proizvoljna dužina |

> `primer1.cu` koristi `HANDLE_ERROR` bez `#include "book.h"` — to je makro iz knjige *CUDA by Example*
> koji samo proverava grešku; na ispitu se slobodno izostavlja.
