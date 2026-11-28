# p_slt.s - slt (bonus, group 2), for the pipeline (2 nops before a register is used)
#
# Expected at the end:
#   x1 = 3, x2 = 5, x3 = -1
#   x4 = 1   (3 < 5)
#   x5 = 0   (5 < 3 is false)
#   x6 = 0   (3 < 3 is false)
#   x7 = 1   (-1 < 3, signed)
#   x8 = 0   (3 < -1 is false)

        addi x1, x0, 3
        addi x2, x0, 5
        addi x3, x0, -1
        nop
        slt  x4, x1, x2
        slt  x5, x2, x1
        slt  x6, x1, x1
        slt  x7, x3, x1
        slt  x8, x1, x3
done:   beq  x0, x0, done        # stop here
        nop
        nop
        nop
