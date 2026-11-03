/*

Napisati MPI program koji izračunava vrednost skalarnog proizvoda dva vektora dimenzije N. 
Pretpostaviti da je N deljivo sa brojem procesa. Vrednosti  vektora a i b se učitavaju u procesu P0.

*/

#include <stdio.h>
#include <mpi.h>

#define N 6
#define N_bar 2

void main(int argc, char *argv[])
{
    int rank, size;
    int a[N], b[N];
    int localSum, sum;

    MPI_Init(&argc, &argv);
    MPI_Comm_size(MPI_COMM_WORLD,&size);
    MPI_Comm_rank(MPI_COMM_WORLD,&rank);

    for (int i=0;i<N;i++)
    {
        a[i]=N-i;
        b[i]=i;
    }


    MPI_Finalize();
}