/*

Svaki od N procesa sadrži 30 realnih brojeva. Napisati MPI program koji nalazi maksimalnu vrednost na svakoj od 30 lokacija, kao i identifikator procesa koji sadrži tu vrednost.

*/

#include <stdio.h>
#include <mpi.h>

int main(int argc, char *argv[]){
    struct{
        double value;
        int rank;
    } in[30], out[30];
    int rank,size;

    MPI_Init(&argc, &argv);
    MPI_Comm_size(MPI_COMM_WORLD, &size);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);

    for(int i=0;i<30;i++)
    {
        in[i].value=rank+1;
        in[i].rank=rank;
    }
    MPI_Reduce(in,out,30,MPI_DOUBLE_INT,MPI_MAXLOC,0,MPI_COMM_WORLD);
    
    if (rank==0)
        for(int i=0; i<30; i++)
            printf("Max at the location %d is %f of P:%d.\n", i, out[i].value, out[i].rank);

    MPI_Finalize();
    return 0;
}