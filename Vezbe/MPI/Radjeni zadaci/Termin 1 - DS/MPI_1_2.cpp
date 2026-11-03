/*

Napisati program koji nalazi sumu n celih brojeva korišćenjem ptp komunikacije tako da svaki proces učestvuje u sumiranju. 

*/

#include <stdio.h>
#include <mpi.h>

int main(int argc, char* argv[])
{
    int size, rank;
    int sum = 0;
    MPI_Status stat;

    MPI_Init(&argc, &argv);
    MPI_Comm_size(MPI_COMM_WORLD, &size);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);

    if (rank == 0)
    {
        sum += rank + 1;
        MPI_Send(&sum, 1, MPI_INT, rank + 1, 0, MPI_COMM_WORLD);
    }
    else
    {
        MPI_Recv(&sum, 1, MPI_INT, rank - 1, 0, MPI_COMM_WORLD, &stat);
        sum += rank + 1;
        
        if (rank < size - 1)
        {
            MPI_Send(&sum, 1, MPI_INT, rank + 1, 0, MPI_COMM_WORLD);
        }
        else
        {
            printf("Process %d: Total sum = %d\n", rank, sum);
        }
    }

    MPI_Finalize();
    return 0;
}
