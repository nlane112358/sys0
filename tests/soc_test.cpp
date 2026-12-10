#include "Vsoc.h"

#include <array>
#include <cassert>
#include <cstdint>
#include <iostream>

void tick(Vsoc& soc) {
    soc.clk = 0;
    soc.eval();

    soc.clk = 1;
    soc.eval();

    soc.clk = 0;
    soc.eval();
}

int main() {
    Vsoc soc;

    std::array<uint32_t, 32> registers{};

    soc.reset = 1;
    tick(soc);

    soc.reset = 0;

    unsigned cycles = 0;

    while (!soc.halted && cycles < 1000) {
        soc.clk = 0;
        soc.eval();

        if (soc.debug_write_enable) {
            unsigned rd = soc.debug_rd;
            registers[rd] = soc.debug_result;
        }

        tick(soc);
        cycles++;
    }

    assert(soc.halted);
    assert(soc.trap_cause == 3);

    assert(registers[0] == 0);
    assert(registers[1] == 101);
    assert(registers[2] == 100);
    assert(registers[3] == 5050);
    assert(registers[4] == 0x80000000u);
    assert(registers[5] == 5050);

    assert(cycles == 307);

    std::cout << "TransistorOS CPU v0.2\n";
    std::cout << "Cycles: " << cycles << "\n";
    std::cout << "Sum: " << registers[3] << "\n";
    std::cout << "RAM readback: "
              << registers[5] << "\n";
    std::cout << "Trap cause: "
              << int(soc.trap_cause) << "\n";

    soc.final();

    std::cout << "SoC integration test passed!\n";

    return 0;
}
