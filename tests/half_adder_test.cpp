
#include "Vhalf_adder.h"
#include <cassert>
#include <iostream>

int main() {
    Vhalf_adder dut;

    for (int a = 0; a <= 1; a++) {
        for (int b = 0; b <= 1; b++) {
            dut.a = a;
            dut.b = b;

            dut.eval();

            int expected = a + b;

            assert(dut.sum == (expected & 1));
            assert(dut.carry == (expected >> 1));

            std::cout
                << a << " + " << b
                << " = "
                << int(dut.carry)
                << int(dut.sum)
                << std::endl;
        }
    }

    dut.final();

    std::cout << "All tests passed!\n";

    return 0;
}

