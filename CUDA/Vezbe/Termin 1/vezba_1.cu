// Vezba 1 (prvi deo blanketa oktobar 2026)
// Za dva niza X i Y duzine n formirati niz Z, gde je Z[i] = (X[i] - Y[i])^2

#include <stdio.h>

#define N 1000
#define BLOCK_SIZE 256

__global__ void kvadratRazlike(float* d_x, float* d_y, float* d_z, int n) {
    int i = blockIdx.x * blockDim.x + threadIdx.x;  // "koji sam ja element?"

    if (i < n)  // niti viska ne rade nista
    {
        float razlika = d_x[i] - d_y[i];
        d_z[i] = razlika * razlika;
    }
}

int main() {
    // nizovi na CPU (host)
    float x[N], y[N], z[N];
    for (int i = 0; i < N; i++) {
        x[i] = i;
        y[i] = 2 * i;
    }

    // pokazivaci na GPU (device)
    float *d_x, *d_y, *d_z;

    // 1. alokacija na GPU
    cudaMalloc((void**)&d_x, N * sizeof(float));
    cudaMalloc((void**)&d_y, N * sizeof(float));
    cudaMalloc((void**)&d_z, N * sizeof(float));

    // 2. kopiranje ulaza CPU -> GPU
    cudaMemcpy(d_x, x, N * sizeof(float), cudaMemcpyHostToDevice);
    cudaMemcpy(d_y, y, N * sizeof(float), cudaMemcpyHostToDevice);

    // 3. poziv kernela: broj blokova zaokruzen navise -> (1000 + 255) / 256 = 4
    int brojBlokova = (N + BLOCK_SIZE - 1) / BLOCK_SIZE;
    kvadratRazlike<<<brojBlokova, BLOCK_SIZE>>>(d_x, d_y, d_z, N);

    // 4. kopiranje rezultata GPU -> CPU
    cudaMemcpy(z, d_z, N * sizeof(float), cudaMemcpyDeviceToHost);

    // prikaz nekoliko vrednosti: (i - 2i)^2 = i^2
    for (int i = 0; i < 5; i++)
        printf("Z[%d] = (%.0f - %.0f)^2 = %.0f\n", i, x[i], y[i], z[i]);
    printf("Z[%d] = %.0f\n", N - 1, z[N - 1]);

    // 5. oslobadjanje GPU memorije
    cudaFree(d_x);
    cudaFree(d_y);
    cudaFree(d_z);

    return 0;
}
