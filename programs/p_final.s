# p_final.s - every instruction in one program, for the pipeline.
# Stores the array [3, 5, 7, 9] at address 64, adds it up in a loop,
# stores the sum at address 96, then uses the rest of the instructions on it.
# 2 nops before a register is used, 3 nops after every branch or jump.
#
# Expected at the end:
#   x5  = 24      sum of the array        x11 = 24     sum loaded back from memory
#   x6  = 0       loop counter            x7  = 96     pointer after the loop
#   x12 = 1       9 < 24 (slt)            x13 = 15     24 - 9
#   x14 = 8       24 and 9                x15 = 25     24 or 9
#   x16 = 4096    lui x16, 1              x18 = -85    lb of the byte 0xAB
#   x19 = 0       skipped by beq          x21 = 0      skipped by jal
#   x20 = 0xA8    return address saved by jal (jal is at 0xA4)

        addi x10, x0, 64        # base address of the array
        addi x1, x0, 3
        addi x2, x0, 5
        addi x3, x0, 7
        sd   x1, 0(x10)
        sd   x2, 8(x10)
        sd   x3, 16(x10)
        addi x4, x0, 9
        nop
        nop
        sd   x4, 24(x10)

        addi x5, x0, 0          # sum
        addi x6, x0, 4          # how many numbers are left
        addi x7, x10, 0         # pointer
        nop
        nop
loop:   ld   x8, 0(x7)
        addi x6, x6, -1
        addi x7, x7, 8
        add  x5, x5, x8
        bne  x6, x0, loop
        nop
        nop
        nop

        sd   x5, 32(x10)        # sum -> address 96
        ld   x11, 32(x10)
        slt  x12, x4, x5
        sub  x13, x5, x4
        and  x14, x5, x4
        or   x15, x5, x4
        lui  x16, 1
        addi x17, x0, -85       # low byte 0xAB
        nop
        nop
        sb   x17, 40(x10)       # byte 0 of address 104
        lb   x18, 40(x10)
        beq  x11, x5, ok        # equal: taken
        nop
        nop
        nop
        addi x19, x0, 99        # skipped
ok:     jal  x20, end
        nop
        nop
        nop
        addi x21, x0, 99        # skipped
end:    beq  x0, x0, end
        nop
        nop
        nop
