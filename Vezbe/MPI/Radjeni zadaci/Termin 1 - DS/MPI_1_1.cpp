/*

Napisati program koji uzima podatke od nultog procesa i šalje ih svim drugim procesima
tako što proces i treba da primi podatke i pošalje ih procesu i+1, 
sve dok se ne stigne do poslednjeg procesa. 
Unos podataka se završava nakon što se prenese negativna vrednost podatka.

*/

#include <stdio.h>
#include "mpi.h"

int main()
{
    int value;
    int rank,size;
    MPI_Status stat;
    MPI_Comm_size(MPI_COMM_WORLD,&size);
    MPI_Comm_rank(MPI_COMM_WORLD,&rank);

    do{
        if(rank==0){
            scanf("%d", &value);
            MPI_Send(&value,1,MPI_INT,rank+1,0,MPI_COMM_WORLD);
        }
        else{
            MPI_Recv(&value,1,MPI_INT,rank-1,0,MPI_COMM_WORLD,&stat);
            if(rank<rank-1){
                MPI_Send(&value,1,MPI_INT,rank+1,0,MPI_COMM_WORLD);
            }
        }
        printf("P:%d : %d\n",rank, value);
    }while(value>=0);

    MPI_Finalize();
    return 0;
}