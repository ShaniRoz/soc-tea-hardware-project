
#include "utilities.h"


#define ACCELERATOR_REG_A		0x80001300	 
#define ACCELERATOR_REG_B		0x80001304	 
#define ACCELERATOR_REG_RESULT		0x80001308	 
#define  ACCELERATOR_REG_CSW		0x8000130C	 


int main ( void )
{
   int reg_a_value, reg_b_value, reg_result_value,reg_status_value;
   int cyc_beg, cyc_end;
   int instr_beg, instr_end;
  

   unsigned int A = 10;
   unsigned int B = 20;
   unsigned int Result;

   INIT_TIMERS
 
   for (int i=0; i <=8; i++) {

   cyc_beg = READ_CYCL_TIMER    //macro to read Cycles counter
   instr_beg = READ_INST_TIMER  //macro to read Instruction counter
  

    WRITE_REG(ACCELERATOR_REG_A, A);        //Write a value to REG_A
    WRITE_REG(ACCELERATOR_REG_B, B);
    reg_a_value = READ_REG(ACCELERATOR_REG_A); // read for testing purpuses
    reg_b_value = READ_REG(ACCELERATOR_REG_B);
   
    
    reg_result_value = READ_REG(ACCELERATOR_REG_RESULT);
    reg_status_value = READ_REG(ACCELERATOR_REG_CSW); //Bit 0 is overflow bit

    cyc_end = READ_CYCL_TIMER
    instr_end = READ_INST_TIMER
  

    printf("\n***TIMING RESULTS ************\n");
    printf("Cycles = %d,  ", cyc_end -cyc_beg);
    printf("Instructions = %d\n", instr_end-instr_beg);
  

    printf("A =  %d, ",reg_a_value);
    printf("B =  %d, ",reg_b_value);
    printf("A*B =  %d\n ",reg_result_value);
    printf("Status =  %d, \n",reg_status_value);

    A = A*5;
    B = B*5;
 
   }   

    return(0);
}