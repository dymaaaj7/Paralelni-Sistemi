/*

Napisati program kojim se elementi gornje trougaone matrice Anxn procesa 0,
šalju u gornju trougaonu matricu Tnxn procesa 1.

*/

#include <mpi.h>
#include <stdio.h>

#define n 5

int main(int argc, char *argv[])
{
    int rank, size, root = 0;
    int a[n][n], t[n][n];
    int blocklengths[n], displacements[n];
    MPI_Datatype tip;
    MPI_Status status;
    MPI_Init(&argc, &argv);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);
    for (int i = 0; i < n; i++)
    {
        blocklengths[i] = n - i;
        displacements[i] = (n + 1) * i;
    }
    MPI_Type_indexed(n, blocklengths, displacements, MPI_INT, &tip);
    MPI_Type_commit(&tip);
    if (rank == 0)
    {
        for (int i = 0; i < n; i++)
            for (int j = 0; j < n; j++)
                a[i][j] = i + j;
        MPI_Send(&a[0][0], 1, tip, 1, 0, MPI_COMM_WORLD);
    }
    else
    {
        for (int i = 0; i < n; i++)
            for (int j = 0; j < n; j++)
                t[i][j] = i + j;
        MPI_Recv(t, 1, tip, root, 0, MPI_COMM_WORLD, &status);
    }
    if (rank == 1)
    {
        for (int i = 0; i < n; i++)
        {
            for (int j = 0; j < n; j++)
                printf("%d ", t[i][j]);
            printf("\n");
        }
    }
    MPI_Type_free(&tip);
    MPI_Finalize();
}