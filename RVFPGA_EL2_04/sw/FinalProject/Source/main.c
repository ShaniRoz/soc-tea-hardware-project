#include <stdio.h>
#include <stdint.h>
#include "utilities.h"

// Register Addresses
#define REG_VIN0      0x80001300
#define REG_VIN1      0x80001304
#define REG_KEY0      0x80001308
#define REG_KEY1      0x8000130C
#define REG_KEY2      0x80001310
#define REG_KEY3      0x80001314
#define REG_CTRL      0x80001318
#define REG_START     0x8000131C
#define REG_DONE      0x80001320
#define REG_VOUT0     0x80001324
#define REG_VOUT1     0x80001328

void wait_for_done() {
    while ((READ_REG(REG_DONE) & 0x1) == 0);
}

int main() {
    const uint32_t key[4] = { 0xA56BABCD, 0x0000FFFF, 0xDEADBEEF, 0x01234567 };

    uint32_t tests[5][2] = {
        {0x12345678, 0x87654321},
        {0x12345679, 0x87654322},
        {0x11111111, 0x22222222},
        {0xCAFEBABE, 0xDEADBEEF},
        {0x00000000, 0xFFFFFFFF}
    };

    for (int i = 0; i < 5; i++) {
        uint32_t plain[2] = { tests[i][0], tests[i][1] };
        uint32_t encrypted[2], decrypted[2];

        // =========================
        // Hardware Encryption
        // =========================
        INIT_TIMERS
        uint64_t start_cycles = READ_CYCL_TIMER;
        uint64_t start_instrs = READ_INST_TIMER;

        // כתיבה למאיץ
        WRITE_REG(REG_VIN0, plain[0]);
        WRITE_REG(REG_VIN1, plain[1]);

        WRITE_REG(REG_KEY0, key[0]);
        WRITE_REG(REG_KEY1, key[1]);
        WRITE_REG(REG_KEY2, key[2]);
        WRITE_REG(REG_KEY3, key[3]);

        // מצב הצפנה
        WRITE_REG(REG_CTRL, 0x0);

        // התחלת פעולה
        WRITE_REG(REG_START, 0x1);

        // המתנה לסיום
        wait_for_done();

        // קריאה של התוצאה המוצפנת
        encrypted[0] = READ_REG(REG_VOUT0);
        encrypted[1] = READ_REG(REG_VOUT1);

        uint64_t end_cycles = READ_CYCL_TIMER;
        uint64_t end_instrs = READ_INST_TIMER;

        uint64_t enc_cycles = end_cycles - start_cycles;
        uint64_t enc_instrs = end_instrs - start_instrs;

        // איפוס start למעבר לדוגמה חדשה
        WRITE_REG(REG_START, 0x0);

        // =========================
        // Hardware Decryption
        // =========================
        INIT_TIMERS
        start_cycles = READ_CYCL_TIMER;
        start_instrs = READ_INST_TIMER;

        // כתיבה למאיץ
        WRITE_REG(REG_VIN0, encrypted[0]);
        WRITE_REG(REG_VIN1, encrypted[1]);

        // מצב פענוח
        WRITE_REG(REG_CTRL, 0x1);

        // התחלת פעולה
        WRITE_REG(REG_START, 0x1);

        // המתנה לסיום
        wait_for_done();

        // קריאה של התוצאה המפוענחת
        decrypted[0] = READ_REG(REG_VOUT0);
        decrypted[1] = READ_REG(REG_VOUT1);

        end_cycles = READ_CYCL_TIMER;
        end_instrs = READ_INST_TIMER;

        uint64_t dec_cycles = end_cycles - start_cycles;
        uint64_t dec_instrs = end_instrs - start_instrs;

        // איפוס start למעבר לדוגמה חדשה
        WRITE_REG(REG_START, 0x0);

        // =========================
        // הדפסה
        // =========================
        printf("\nTest %d:\n", i + 1);
        printf("Input:          %08X %08X\n", plain[0], plain[1]);
        printf("Encrypted:      %08X %08X\n", encrypted[0], encrypted[1]);
        printf("Encrypt Time:   Cycles = %llu, Instructions = %llu\n", enc_cycles, enc_instrs);
        printf("Decrypted:      %08X %08X\n", decrypted[0], decrypted[1]);
        printf("Decrypt Time:   Cycles = %llu, Instructions = %llu\n", dec_cycles, dec_instrs);

        WRITE_REG(REG_START, 0x0);

    }

    return 0;
}
