// Termin 3, slajdovi 99-111: transponovanje preko DELJIVE memorije + padding.
// Blok učita svoj tajl u shared (koalesced), __syncthreads(), pa upiše
// transponovano (koalesced). +1 u [BLOCK_DIM][BLOCK_DIM+1] razbija poravnanje
// kolona na 32 -> nema konflikata banaka (slajdovi 108-109).
// Na slajdovima je BLOCK_DIM=32; ovde 4, da se logika vidi na matrici 8x8.

#include <stdio.h>

#define N 8 // dimenzija kvadratne matrice
#define BLOCK_DIM 4 // na slajdovima 32 (tajl = ceo blok niti)

// GLOBAL — kernel: blok obrađuje jedan tajl matrice
__global__ void transpose(float *odata, float *idata, int width, int height)
{
    // BLOCK_DIM+1 = PADDING: kolone više nisu poravnate na 32
    __shared__ float block[BLOCK_DIM][BLOCK_DIM + 1];

    // 1) učitavanje tajla u deljivu memoriju (red po red -> koalesced)
    unsigned int xIndex = blockIdx.x * BLOCK_DIM + threadIdx.x;
    unsigned int yIndex = blockIdx.y * BLOCK_DIM + threadIdx.y;
    if ((xIndex < width) && (yIndex < height)) {
        unsigned int index_in = yIndex * width + xIndex;
        block[threadIdx.y][threadIdx.x] = idata[index_in];
    }
    __syncthreads(); // svi moraju završiti učitavanje pre upisa

    // 2) upis transponovanog tajla (blockIdx.x i blockIdx.y ZAMENJENI!)
    xIndex = blockIdx.y * BLOCK_DIM + threadIdx.x;
    yIndex = blockIdx.x * BLOCK_DIM + threadIdx.y;
    if ((xIndex < height) && (yIndex < width)) {
        unsigned int index_out = yIndex * height + xIndex;
        odata[index_out] = block[threadIdx.x][threadIdx.y]; // čitanje po koloni
    }
}

// HOST — priprema i pokretanje GPU posla
__host__ void transpose_on_device(float *h_in, float *h_out)
{
    int size = N * N * sizeof(float);
    float *d_in, *d_out;

    cudaMalloc((void **)&d_in, size);
    cudaMalloc((void **)&d_out, size);
    cudaMemcpy(d_in, h_in, size, cudaMemcpyHostToDevice);

    dim3 block(BLOCK_DIM, BLOCK_DIM);
    dim3 grid((N + BLOCK_DIM - 1) / BLOCK_DIM, (N + BLOCK_DIM - 1) / BLOCK_DIM);
    transpose<<<grid, block>>>(d_out, d_in, N, N);

    cudaMemcpy(h_out, d_out, size, cudaMemcpyDeviceToHost);
    cudaFree(d_in);
    cudaFree(d_out);
}

int main()
{
    float in[N][N];
    float out[N][N];

    for (int y = 0; y < N; y++)
        for (int x = 0; x < N; x++)
            in[y][x] = y * N + x;

    transpose_on_device((float *)in, (float *)out);

    printf("Ulaz:\n");
    for (int y = 0; y < N; y++) {
        for (int x = 0; x < N; x++)
            printf("%4.0f", in[y][x]);
        printf("\n");
    }
    printf("Transponovano:\n");
    for (int y = 0; y < N; y++) {
        for (int x = 0; x < N; x++)
            printf("%4.0f", out[y][x]);
        printf("\n");
    }
    return 0;
}
