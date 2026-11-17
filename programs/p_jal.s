# p_jal.s - jal (bonus, group 2), for the pipeline
# 3 nops after every jump or branch (they are decided in MEM).
#
# Expected at the end:
#   x1 = 8    (jal x1 saves the address of the instruction after it: 4 + 4)
#   x5 = 1
#   x6 = 0    (jumped over)
#   x7 = 7
#   x8 = 0    (jumped over)
#   x9 = 9    (x1 + x5: the saved return address is usable)
#   x0 = 0    (jal x0 jumps without saving anything)

        addi x5, x0, 1
        jal  x1, target         # x1 = 8, go to target
        nop
        nop
        nop
        addi x6, x0, 99         # skipped
target: addi x7, x0, 7
        jal  x0, end            # plain jump
        nop
        nop
        nop
        addi x8, x0, 99         # skipped
end:    add  x9, x1, x5
done:   beq  x0, x0, done
        nop
        nop
        nop
