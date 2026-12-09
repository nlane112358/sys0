#include "Vcpu.h"

#include <array>
#include <cstdint>
#include <cassert>
#include <iostream>

constexpr uint32_t program[] = {
    0x00A00093,
    0x01400113,
    0x002081B3,
    0x40118233,
    0xFFB20293,
    0x00000000
};

void tick(Vcpu& cpu) {
    cpu.clk = 0;
    cpu.eval();

    cpu.clk = 1;
    cpu.eval();

    cpu.clk = 0;
    cpu.eval();
}

int main() {
    Vcpu cpu;

    std::array<uint32_t, 32> registers{};

    cpu.instruction = 0;
    cpu.reset = 1;

    tick(cpu);

    cpu.reset = 0;

    unsigned cycles = 0;

    while (!cpu.halted && cycles < 100) {
        cpu.clk = 0;
        cpu.eval();

        uint32_t pc = cpu.instruction_address;
        uint32_t index = pc / 4;

        assert((pc & 3) == 0);
        assert(index < sizeof(program) /
                       sizeof(program[0]));

        cpu.instruction = program[index];
        cpu.eval();

        std::cout << "PC: 0x"
                  << std::hex << pc
                  << " Instruction: 0x"
                  << cpu.instruction;

        if (cpu.debug_write_enable) {
            unsigned rd = cpu.debug_rd;
            uint32_t value = cpu.debug_result;

            registers[rd] = value;

            std::cout << std::dec
                      << " -> x" << rd
                      << " = " << value;
        }

        std::cout << "\n";

        tick(cpu);
        cycles++;
    }

    assert(cpu.halted);
    assert(cycles == 6);

    assert(registers[0] == 0);
    assert(registers[1] == 10);
    assert(registers[2] == 20);
    assert(registers[3] == 30);
    assert(registers[4] == 20);
    assert(registers[5] == 15);

    cpu.final();

    std::cout
        << "CPU integration test passed!\n";

    return 0;
}

