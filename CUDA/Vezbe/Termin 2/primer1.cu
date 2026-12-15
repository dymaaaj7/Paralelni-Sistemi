// Termin 2, slajdovi 71-72: dobar (koalesced) vs loš (strided) pristup
// memoriji. Poenta: kada 32 niti warpa diraju susedne adrese, savršen je
// "coalesced" transfer (1 keš linija za ceo warp); raštrkan pristup — svaka nit
// povlači svoju keš liniju, i to je visekratno sporije.
// Ovaj primer je o SEMI PRISTUPA memoriji, ne o rezultatu.
#include <stdio.h>
#define N_THREADS 1024  // niti u bloku
#define STRIDE 1000     // korak za "los" primer (slajd 72)

// DOBRO (slajd 71: good_kernel): susedne niti -> susedni elementi niza x.
// 32 niti warpa pogadaju istu kes liniju -> ceo warp u jednom transferu.
__global__ void coalesced_write_kernel(float* x) {
    int tid = threadIdx.x + blockDim.x * blockIdx.x;
    x[tid] = threadIdx.x;
}

// LOSE (slajd 72: bad_kernel): niti iz istog warpa pristupaju elementima
// razmaknutim za 1000 mesta ("strided" access) -> svaki pristup je posebna
// kes linija -> nema prostorne lokalnosti, lose performanse.
__global__ void strided_write_kernel(float* x) {
    int tid = threadIdx.x + blockDim.x * blockIdx.x;
    x[STRIDE * tid] = threadIdx.x;
}

int main(void) {
    float* d_x;

    // dovoljno memorije i za najracarkaniji (strided) pristup
    cudaMalloc((void**)&d_x, STRIDE * N_THREADS * sizeof(float));

    coalesced_write_kernel<<<1, N_THREADS>>>(d_x);  // 1 transfer po warpu
    strided_write_kernel<<<1, N_THREADS>>>(d_x);    // 32 transfera po warpu

    cudaFree(d_x);
    return 0;
}
