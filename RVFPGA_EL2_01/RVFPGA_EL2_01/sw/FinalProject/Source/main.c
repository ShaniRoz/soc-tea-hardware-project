#include <stdio.h>
#include <stdint.h>
#include "utilities.h"

#define NUM_TESTS 5

void encrypt(uint32_t Vin[2], uint32_t Vout[2], const uint32_t k[4]) {
    uint32_t v0 = Vin[0], v1 = Vin[1], sum = 0;
    for (int i = 0; i < 32; i++) {
        sum += 0x9e3779b9;
        v0 += ((v1 << 4) + k[0]) ^ (v1 + sum) ^ ((v1 >> 5) + k[1]);
        v1 += ((v0 << 4) + k[2]) ^ (v0 + sum) ^ ((v0 >> 5) + k[3]);
    }
    Vout[0] = v0;
    Vout[1] = v1;
}

void decrypt(uint32_t Vin[2], uint32_t Vout[2], const uint32_t k[4]) {
    uint32_t v0 = Vin[0], v1 = Vin[1], sum = 0xC6EF3720;
    for (int i = 0; i < 32; i++) {
        v1 -= ((v0 << 4) + k[2]) ^ (v0 + sum) ^ ((v0 >> 5) + k[3]);
        v0 -= ((v1 << 4) + k[0]) ^ (v1 + sum) ^ ((v1 >> 5) + k[1]);
        sum -= 0x9e3779b9;
    }
    Vout[0] = v0;
    Vout[1] = v1;
}

int main() {
    const uint32_t key[4] = {0xA56BABCD, 0x0000FFFF, 0xDEADBEEF, 0x01234567};

    uint32_t test_data[NUM_TESTS][2] = {
        {0x12345678, 0x87654321},
        {0x12345679, 0x87654322},
        {0x11111111, 0x22222222},
        {0xCAFEBABE, 0xDEADBEEF},
        {0x00000000, 0xFFFFFFFF}
    };

    for (int i = 0; i < NUM_TESTS; i++) {
        uint32_t encrypted[2], decrypted[2];

        INIT_TIMERS
        uint64_t start_cycles = READ_CYCL_TIMER;
        uint64_t start_instrs = READ_INST_TIMER;

        encrypt(test_data[i], encrypted, key);

        uint64_t end_cycles = READ_CYCL_TIMER;
        uint64_t end_instrs = READ_INST_TIMER;

        printf("\nTest %d:\n", i + 1);
        printf("Input:      %08X %08X\n", test_data[i][0], test_data[i][1]);
        printf("Encrypted:  %08X %08X\n", encrypted[0], encrypted[1]);
        printf("Encrypt Time:  Cycles = %llu, Instructions = %llu\n", end_cycles - start_cycles, end_instrs - start_instrs);

        INIT_TIMERS
        start_cycles = READ_CYCL_TIMER;
        start_instrs = READ_INST_TIMER;

        decrypt(encrypted, decrypted, key);

        end_cycles = READ_CYCL_TIMER;
        end_instrs = READ_INST_TIMER;

        printf("Decrypted:  %08X %08X\n", decrypted[0], decrypted[1]);
        printf("Decrypt Time:  Cycles = %llu, Instructions = %llu\n", end_cycles - start_cycles, end_instrs - start_instrs);
    }

    return 0;
}
