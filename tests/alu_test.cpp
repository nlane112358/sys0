#include "Valu.h"

#include <cassert>
#include <cstdint>
#include <iostream>

void check(Valu& dut, uint32_t a, uint32_t b, uint8_t op,
           uint32_t expected_result, bool expected_carry = false,
           bool expected_overflow = false) {
    dut.a = a;
    dut.b = b;
    dut.op = op;
    dut.eval();

    assert(dut.result == expected_result);
    assert(dut.zero == (expected_result == 0));
    assert(dut.negative == ((expected_result >> 31) != 0));
    assert(dut.carry == expected_carry);
    assert(dut.overflow == expected_overflow);
}

int main() {
    Valu dut;

    constexpr uint8_t add = 0x0;
    constexpr uint8_t sub = 0x1;
    constexpr uint8_t bit_and = 0x2;
    constexpr uint8_t bit_or = 0x3;
    constexpr uint8_t bit_xor = 0x4;
    constexpr uint8_t sll = 0x5;
    constexpr uint8_t srl = 0x6;
    constexpr uint8_t sra = 0x7;
    constexpr uint8_t slt = 0x8;
    constexpr uint8_t sltu = 0x9;

    check(dut, 0xffffffff, 1, add, 0, true);
    check(dut, 0x7fffffff, 1, add, 0x80000000, false, true);
    check(dut, 5, 3, sub, 2, true);
    check(dut, 3, 5, sub, 0xfffffffe);
    check(dut, 0x80000000, 1, sub, 0x7fffffff, true, true);

    check(dut, 0xf0f0a55a, 0x0ff00ff0, bit_and, 0x00f00550);
    check(dut, 0xf0f0a55a, 0x0ff00ff0, bit_or, 0xfff0affa);
    check(dut, 0xf0f0a55a, 0x0ff00ff0, bit_xor, 0xff00aaaa);

    check(dut, 1, 0xffffffe4, sll, 16);
    check(dut, 0x80000000, 4, srl, 0x08000000);
    check(dut, 0x80000000, 4, sra, 0xf8000000);

    check(dut, 0xffffffff, 1, slt, 1);
    check(dut, 0x80000000, 0x7fffffff, slt, 1);
    check(dut, 0xffffffff, 1, sltu, 0);
    check(dut, 1, 2, sltu, 1);

    check(dut, 123, 456, 0xf, 0);

    dut.final();
    std::cout << "ALU: all tests passed!\n";
    return 0;
}
