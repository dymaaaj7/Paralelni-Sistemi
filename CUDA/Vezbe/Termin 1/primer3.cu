#include <stdio.h>
#define SIZE 16
#define BLOCKSIZE 4

__device__ int compare(int a, int b) {
    if (a == b) return 1;
    return 0;
}

__global__ void compute(int* d_in, int* d_out) {
    d_out[threadIdx.x] = 0;
    for (int i = 0; i < SIZE / BLOCKSIZE; i++) {
        int val = d_in[i * BLOCKSIZE + threadIdx.x];
        d_out[threadIdx.x] += compare(val, 6);
    }
}

__host__ void outer_compute(int* in_array, int* out_array) {
    int *d_in_array, *d_out_array;
    cudaMalloc((void**)&d_in_array, SIZE * sizeof(int));
    cudaMalloc((void**)&d_out_array, BLOCKSIZE * sizeof(int));
    cudaMemcpy(d_in_array, in_array, SIZE * sizeof(int),
               cudaMemcpyHostToDevice);
    compute<<<1, BLOCKSIZE>>>(d_in_array, d_out_array);
    cudaMemcpy(out_array, d_out_array, BLOCKSIZE * sizeof(int),
               cudaMemcpyDeviceToHost);
    cudaFree(d_in_array);
    cudaFree(d_out_array);
}

int main() {
    int in_array[SIZE] = {1, 6, 3, 6, 6, 2, 6, 8, 6, 6, 11, 6, 6, 14, 6, 16};
    int out_array[BLOCKSIZE];
    int sum = 0;

    outer_compute(in_array, out_array);

    for (int i = 0; i < BLOCKSIZE; i++) sum += out_array[i];
    printf("%d", sum);

    return 0;
}