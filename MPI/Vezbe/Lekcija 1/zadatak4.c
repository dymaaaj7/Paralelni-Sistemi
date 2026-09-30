/*

Napisati MPI program koji realizuje množenje matrice Amxn i matrice Bnxk, čime
se dobija i prikazuje rezultujuća matrica Cmxk.

Izračunavanje se obavlja tako što master proces šalje svakom procesu po jednu
kolonu matrice A i po jednu vrstu matrice B.

Svi elementi kolone matrice A se šalju odjednom.

Svi procesi učestvuju u izračunavanjima potrebnim za generisanje rezultata.

Zadatak rešiti isključivo primenom grupnih operacija

*/

#include <mpi.h>
#include <stdio.h>

#define m 3
#define n 4
#define k 5

int main(int argc, char *argv[])
{
    int rank, size, root = 0;
    int a[m][n], b[n][k], c[m][k];
    int local_a[m], local_b[k], local_c[m][k];

    MPI_Datatype vector, column;

    MPI_Init(&argc, &argv);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);
    MPI_Type_vector(m, 1, n, MPI_INT, &vector);
    MPI_Type_commit(&vector);
    MPI_Type_create_resized(vector, 0, sizeof(int), &column);
    MPI_Type_commit(&column);

    if (rank == root)
    {
        for (int i = 0; i < m; i++)
            for (int j = 0; j < n; j++)
                a[i][j] = i + j;
        for (int i = 0; i < n; i++)
            for (int j = 0; j < k; j++)
                b[i][j] = i + j;
    }
    MPI_Scatter(a, 1, column, local_a, m, MPI_INT, root, MPI_COMM_WORLD);
    MPI_Scatter(b, k, MPI_INT, local_b, k, MPI_INT, root, MPI_COMM_WORLD);

    for (int i = 0; i < m; i++)
        for (int j = 0; j < k; j++)
            local_c[i][j] = local_a[i] * local_b[j];

    MPI_Reduce(local_c, c, m * k, MPI_INT, MPI_SUM, root, MPI_COMM_WORLD);

    if (rank == root)
    {
        printf("Matrica C:\n");
        for (int i = 0; i < m; i++)
        {
            for (int j = 0; j < k; j++)
                printf("%d ", c[i][j]);
            printf("\n");
        }
    }

    MPI_Type_free(&column);
    MPI_Type_free(&vector);
    MPI_Finalize();
    return 0;
}
