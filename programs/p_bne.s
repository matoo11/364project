# p_bne.s - bne (bonus, group 1), for the pipeline
# 2 nops before a register is used, 3 nops after every branch.
#
# A loop that counts x1 down from 3 to 0 and adds it to x2 each time.
# Expected at the end:
#   x1 = 0
#   x2 = 6    (3 + 2 + 1)
#   x3 = 1    (runs after the loop)
#   x4 = 7    (runs: the last bne is not taken)
#   x5 = 0    (never runs)

        addi x1, x0, 3          # counter
        addi x2, x0, 0          # sum
        nop
        nop
loop:   add  x2, x2, x1
        addi x1, x1, -1
        nop
        nop
        bne  x1, x0, loop       # taken while x1 != 0 (backwards)
        nop
        nop
        nop
        addi x3, x0, 1
        bne  x1, x0, bad        # x1 = 0: not taken
        nop
        nop
        nop
        addi x4, x0, 7
done:   beq  x0, x0, done
        nop
        nop
        nop
bad:    addi x5, x0, 99
