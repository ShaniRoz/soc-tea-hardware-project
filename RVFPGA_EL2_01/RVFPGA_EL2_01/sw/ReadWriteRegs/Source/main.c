#include <utilities.h>

int main ( void )
{
    int switches_value;

    WRITE_REG(GPIO_INOUT, 0xFFFf);	//enable output

    while (1) { 
       switches_value = READ_REG(GPIO_SWs);	//read switches
       switches_value = switches_value >> 16;	//shift to 16 LSB
       WRITE_REG(GPIO_LEDs,switches_value);	//Copy to LEDSs
 
    }

    return(0);
}