/*

Napisati program kojim se elementi donje trougaone matrice Anxn procesa 0, salju
u gornju trougaonu matricu Tnxn procesa 1.

*/

#include <mpi.h>
#include <stdio.h>

#define n 5

int main(int argc, char *argv[])
{
    int rank, size, root = 0;
    int a[n][n], t[n][n];
    int displacements[n], blocklengths[n];
    MPI_Status status;
    MPI_Datatype donja;
    MPI_Datatype gornja;
    MPI_Init(&argc, &argv);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);

    if (rank == root)
    {
        for (int i = 0; i < n; i++)
        {
            blocklengths[i] = i + 1;
            displacements[i] = n * i;
        }
        MPI_Type_indexed(n, blocklengths, displacements, MPI_INT, &donja);
        MPI_Type_commit(&donja);
    }
    else
    {
        for (int i = 0; i < n; i++)
        {
            blocklengths[i] = n - i;
            displacements[i] = (n + 1) * i;
        }
        MPI_Type_indexed(n, blocklengths, displacements, MPI_INT, &gornja);
        MPI_Type_commit(&gornja);
    }

    if (rank == root)
    {
        for (int i = 0; i < n; i++)
            for (int j = 0; j < n; j++)
                a[i][j] = i + j;
        MPI_Send(&a[0][0], 1, donja, 1, 0, MPI_COMM_WORLD);
    }
    else
    {
        for (int i = 0; i < n; i++)
            for (int j = 0; j < n; j++)
                t[i][j] = i + j;
        MPI_Recv(t, 1, gornja, root, 0, MPI_COMM_WORLD, &status);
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
    if (rank == root)
        MPI_Type_free(&donja);
    else
        MPI_Type_free(&gornja);
    MPI_Finalize();
}