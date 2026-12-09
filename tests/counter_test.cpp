#include "Vcounter.h"
#include <cassert>
#include <iostream>

void tick(Vcounter& dut) {
    dut.clk = 0;
    dut.eval();

    dut.clk = 1;
    dut.eval();

    dut.clk = 0;
    dut.eval();
}

int main() {
    Vcounter dut;

    dut.enable = 0;
    dut.reset = 1;

    tick(dut);

    assert(dut.count == 0);

    dut.reset = 0;
    dut.enable = 1;

    for (unsigned i = 1; i <= 1000; i++) {
        tick(dut);
        assert(dut.count == i);
    }

    dut.enable = 0;

    for (int i = 0; i < 100; i++) {
        tick(dut);
        assert(dut.count == 1000);
    }

    dut.reset = 1;
    tick(dut);

    assert(dut.count == 0);

    dut.final();

    std::cout << "Counter: all tests passed!\n";

    return 0;
}

