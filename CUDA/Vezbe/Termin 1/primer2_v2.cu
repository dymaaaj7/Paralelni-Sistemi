#include <stdio.h>
#include <book.h>
#define N 10

__global__ void add(int *a, int *b, int *c)
{
    // Obrada podataka sa tid indeksom
    int tid = threadIdx.x;
    c[tid] = a[tid] + b[tid];
}

int main(void)
{
    int a[N];
    int b[N];
    int c[N];
    int *dev_a;
    int *dev_b;
    int *dev_c;
    // alokacija memorije na GPU
    HANDLE_ERROR(cudaMalloc((void **)&dev_a, N * sizeof(int)));
    HANDLE_ERROR(cudaMalloc((void **)&dev_b, N * sizeof(int)));
    HANDLE_ERROR(cudaMalloc((void **)&dev_c, N * sizeof(int)));
    // inicijalizacija nizova a i b, na CPU
    for (int i = 0; i < N; i++)
    {
        a[i] = -i;
        b[i] = i * i;
    }
    // kopiranje nizova a i b na GPU
    HANDLE_ERROR(cudaMemcpy(dev_a, a, N * sizeof(int), cudaMemcpyHostToDevice));
    HANDLE_ERROR(cudaMemcpy(dev_b, b, N * sizeof(int), cudaMemcpyHostToDevice));
    add<<<1, N>>>(dev_a, dev_b, dev_c);
    // kopiranje niza c sa GPU na CPU
    HANDLE_ERROR(cudaMemcpy(c, dev_c, N * sizeof(int), cudaMemcpyDeviceToHost));
    // prikaz rezultata
    for (int i = 0; i < N; i++)
    {
        printf("%d + %d = %d\n", a[i], b[i], c[i]);
    }
    // oslobađanje GPU memorije
    cudaFree(dev_a);
    cudaFree(dev_b);
    cudaFree(dev_c);
    return 0;
}