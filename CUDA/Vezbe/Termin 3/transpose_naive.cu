// Termin 3, slajdovi 96-98: transponovanje matrice — NAIVNO rešenje.
// Svaka nit prenosi po jedan element (x,y) na mesto (y,x).
// Problem: citanje je koalesced, ali upis ima korak = height (strided) — sporo.
// Poredjenje sa optimizovanom verzijom: transpose.cu (slajdovi 99-111).

#include <stdio.h>

#define WIDTH 4   // kolone ulazne matrice
#define HEIGHT 3  // vrste ulazne matrice

// GLOBAL — kernel: po jedna nit po elementu matrice
__global__ void transpose_naive(float* odata, float* idata, int width,
                                int height) {
    int xIndex = blockDim.x * blockIdx.x + threadIdx.x;
    int yIndex = blockDim.y * blockIdx.y + threadIdx.y;
    if (xIndex < width && yIndex < height) {
        int index_in = xIndex + width * yIndex;  // (x,y) u ulazu (red-major)
        int index_out =
            yIndex + height * xIndex;  // isto mesto u izlazu = (y,x)
        odata[index_out] = idata[index_in];
    }
}

// HOST — priprema i pokretanje GPU posla
__host__ void transpose_on_device(float* h_in, float* h_out) {
    int size = WIDTH * HEIGHT * sizeof(float);
    float *d_in, *d_out;

    cudaMalloc((void**)&d_in, size);
    cudaMalloc((void**)&d_out, size);
    cudaMemcpy(d_in, h_in, size, cudaMemcpyHostToDevice);

    // grid 2D: za svaku dimenziju zaokruzimo naviše (kao +127 iz termina 1,
    // samo u 2D)
    dim3 block(4, 4);
    dim3 grid((WIDTH + block.x - 1) / block.x,
              (HEIGHT + block.y - 1) / block.y);
    transpose_naive<<<grid, block>>>(d_out, d_in, WIDTH, HEIGHT);

    cudaMemcpy(h_out, d_out, size, cudaMemcpyDeviceToHost);
    cudaFree(d_in);
    cudaFree(d_out);
}

int main() {
    float in[HEIGHT][WIDTH];
    float out[WIDTH][HEIGHT];  // dimenzije se menjaju: W×H -> H×W

    for (int y = 0; y < HEIGHT; y++)
        for (int x = 0; x < WIDTH; x++) in[y][x] = y * WIDTH + x;

    transpose_on_device((float*)in, (float*)out);

    printf("Ulaz (%dx%d):\n", HEIGHT, WIDTH);
    for (int y = 0; y < HEIGHT; y++) {
        for (int x = 0; x < WIDTH; x++) printf("%5.0f", in[y][x]);
        printf("\n");
    }
    printf("Transponovano (%dx%d):\n", WIDTH, HEIGHT);
    for (int y = 0; y < WIDTH; y++) {
        for (int x = 0; x < HEIGHT; x++) printf("%5.0f", out[y][x]);
        printf("\n");
    }
    return 0;
}
