/*

Napisati MPI program koji nalazi minimalnu i maximalnu vrednost zadate promenljive za N procesa kao i identifikatore procesa koji sadrže te vrednosti.

*/

#include <stdio.h>
#include <mpi.h>

int main(int argc, char *argv[]){
    struct {
        int rank;
        double value;
    }in,out;
    int rank, size;

    MPI_Init(&argc, &argv);
    MPI_Comm_size(MPI_COMM_WORLD,&size);
    MPI_Comm_rank(MPI_COMM_WORLD,&rank);

    in.value=rank+1;
    in.rank=rank;

    MPI_Reduce(&in,&out,1,MPI_DOUBLE_INT,MPI_MINLOC,0,MPI_COMM_WORLD);
    if(rank==0)
        printf("Min is:%d of P:%d.\n", out.value, out.rank);

    MPI_Reduce(&in,&out,1,MPI_DOUBLE_INT,MPI_MAXLOC,0,MPI_COMM_WORLD);
    if(rank==0)
        printf("Max is:%d of P:%d.\n", out.value, out.rank);

    MPI_Finalize();
    return 0;
}