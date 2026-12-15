// Termin 2, slajd 78: Laplace-ov operator (2D stencil).
// Dve lekcije odjednom:
//  1) lokalne promenljive kernela (i, j, id) -> smestaju se u REGISTRE (sl. 78)
//  2) prvi 2D primer: i blokovi i niti imaju .x i .y koordinate
#include <stdio.h>
#define I 64  // visina mreze (broj redova)
#define J 64  // sirina mreze (broj kolona)

// Svaka nit obradjuje JEDNU tacku (i, j) mreze:
// u2 = prosecna vrednost 4 suseda u1 (gore, dole, levo, desno).
// Ivicne tacke nemaju 4 suseda -> samo se kopiraju.
__global__ void laplacian_kernel(int height, int width, const float* u1,
                                 float* u2) {
    int i = threadIdx.x + blockIdx.x * blockDim.x;  // kolona
    int j = threadIdx.y + blockIdx.y * blockDim.y;  // red
    int id = i + j * height;                        // ravni indeks u 2D nizu

    if (i == 0 || i == height - 1 || j == 0 || j == width - 1) {
        u2[id] = u1[id];  // ivica: nema sve susede
    } else {
        u2[id] = 0.25f * (u1[id - 1] + u1[id + 1] +            // levo, desno
                          u1[id - height] + u1[id + height]);  // gore, dole
    }
}

int main(void) {
    float u1[I * J];  // ulazna mreza (host)
    float u2[I * J];  // izlazna mreza (host)
    float *d_u1, *d_u2;

    // inicijalizacija: svuda 0, samo centralna tacka "vruca" (100)
    for (int j = 0; j < J; j++)
        for (int i = 0; i < I; i++)
            u1[i + j * I] = (i == I / 2 && j == J / 2) ? 100.0f : 0.0f;

    cudaMalloc((void**)&d_u1, I * J * sizeof(float));
    cudaMalloc((void**)&d_u2, I * J * sizeof(float));
    cudaMemcpy(d_u1, u1, I * J * sizeof(float), cudaMemcpyHostToDevice);

    // 2D konfiguracija: blok 16x16 niti, grid (I/16) x (J/16) blokova
    dim3 block(16, 16);
    dim3 grid(I / 16, J / 16);
    laplacian_kernel<<<grid, block>>>(I, J, d_u1, d_u2);

    cudaMemcpy(u2, d_u2, I * J * sizeof(float), cudaMemcpyDeviceToHost);

    // posle jedne iteracije: "vrucа" tacka se razlila na susede (svaki po 25)
    printf("u1 centar     = %.1f\n", u1[I / 2 + (J / 2) * I]);
    printf("u2 centar     = %.1f (25+25+25+25)\n", u2[I / 2 + (J / 2) * I]);
    printf("u2 desno od c = %.1f (25%% od centra)\n",
           u2[I / 2 + 1 + (J / 2) * I]);

    cudaFree(d_u1);
    cudaFree(d_u2);
    return 0;
}
