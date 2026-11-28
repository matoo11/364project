# p_addi.s - addi (bonus, group 1), for the pipeline (2 nops before a register is used)
#
# Expected at the end:
#   x1 = 10
#   x2 = -3
#   x3 = 7     (10 - 3, negative immediate)
#   x4 = 7     (x1 + x2)
#   x5 = 2057  (10 + 2047, the largest 12-bit immediate)
#   x0 = 0     (addi x0 must not change x0)

        addi x1, x0, 10
        addi x2, x0, -3
        addi x0, x0, 99         # writing x0 is ignored
        nop
        addi x3, x1, -3
        add  x4, x1, x2
        addi x5, x1, 2047
done:   beq  x0, x0, done        # stop here
        nop
        nop
        nop
