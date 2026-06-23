#include "psp_api.h"
#include "bsp_external_interrupts.h"
#include "psp_ext_interrupts_eh1.h"
#include "bsp_timer.h"
#include "bsp_printf.h"
#include "stdint.h"
#include <stdio.h>

#define INIT_TIMERS pspMachinePerfMonitorEnableAll();\
pspMachinePerfCounterSet(D_PSP_COUNTER0, D_CYCLES_CLOCKS_ACTIVE);\
pspMachinePerfCounterSet(D_PSP_COUNTER1, D_INSTR_COMMITTED_ALL);

#define READ_CYCL_TIMER pspMachinePerfCounterGet(D_PSP_COUNTER0);
#define READ_INST_TIMER pspMachinePerfCounterGet(D_PSP_COUNTER1);

#define SegCharEn_ADDR   	0x80001004
#define SegCharEn      		0x0

#define SegEn_ADDR      0x80001038
#define SegDig_ADDR     0x8000103C

#define GPIO_SWs        0x80001400
#define GPIO_LEDs       0x80001404
#define GPIO_INOUT      0x80001408
#define RGPIO_INTE      0x8000140C
#define RGPIO_PTRIG     0x80001410
#define RGPIO_CTRL      0x80001418
#define RGPIO_INTS      0x8000141C

#define GPIO2_BTNs      0x80001800
#define GPIO2_INOUT     0x80001808
#define RGPIO2_INTE     0x8000180C
#define RGPIO2_PTRIG    0x80001810
#define RGPIO2_CTRL     0x80001818
#define RGPIO2_INTS     0x8000181C

#define RPTC_CNTR       0x80001200
#define RPTC_HRC        0x80001204
#define RPTC_LRC        0x80001208
#define RPTC_CTRL       0x8000120c

#define Select_INT      0x80001018

#define READ_REG(dir) (*(volatile unsigned *)dir)
#define WRITE_REG(dir, value) (*(volatile unsigned *)dir) = (value)

#define SETBIT(dir, m) (*(volatile unsigned *)dir |= (1<<m))
#define RESETBIT(dir, m) (*(volatile unsigned *)dir &= ~(1<<m))
#define TOGGLEBIT(dir, m) (*(volatile unsigned *)dir ^= (1<<m))

void DefaultInitialization(void);
void ExternalIntLine_Initialization(u32_t uiSourceId, u32_t priority, fptrPspInterruptHandler_t pTestIsr);
void Enable_Interrupts(void);