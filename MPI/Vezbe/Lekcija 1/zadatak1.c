/*

Napisati program kojim se korišćenjem izvedenih tipova podataka vrši
slanje kolone 0 procesa 0 u vrstu 0 procesa 1

*/

#include <mpi.h>
#include <stdio.h>

#define n 4

int main(int argc, char *argv[])
{
    int rank, size, root = 0;
    int a[n][n];

    MPI_Datatype tip;
    MPI_Status status;
    MPI_Init(&argc, &argv);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);
    MPI_Type_vector(n, 1, n, MPI_INT, &tip);
    MPI_Type_commit(&tip);
    if (rank == root)
    {
        for (int i = 0; i < n; i++)
        {
            for (int j = 0; j < n; j++)
            {
                a[i][j] = i + j;
            }
        }
        MPI_Send(&a[0][0], 1, tip, 1, 0, MPI_COMM_WORLD);
    }
    else
    {
        for (int i = 0; i < n; i++)
        {
            for (int j = 0; j < n; j++)
            {
                a[i][j] = i + j;
            }
        }
        MPI_Recv(&a[0][0], n, MPI_INT, root, 0, MPI_COMM_WORLD, &status);
        for (int i = 0; i < n; i++)
            printf("%d ", a[0][i]);
    }

    MPI_Type_free(&tip);
    MPI_Finalize();
    return 0;
}