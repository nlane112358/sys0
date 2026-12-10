
    addi x1, x0, 1
    addi x2, x0, 100
    addi x3, x0, 0

loop:
    add  x3, x3, x1
    addi x1, x1, 1
    bge  x2, x1, loop

    lui  x4, 0x80000
    sw   x3, 0(x4)
    lw   x5, 0(x4)

    ebreak
