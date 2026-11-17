# p3_branch_pipe.s - p3_branch.s for the pipeline.
# 2 nops before a register is used, and 3 nops after every branch: the branch is
# decided in MEM, so the 3 instructions behind it are fetched whatever happens.
# Same expected values as p3_branch.s.

        ld   x1, 0(x0)          # x1 = 5
        ld   x2, 8(x0)          # x2 = 7
        nop
        nop
        beq  x1, x2, skip1      # not taken
        nop
        nop
        nop
        add  x3, x1, x2         # x3 = 12
skip1:  beq  x1, x1, skip2      # taken
        nop
        nop
        nop
        add  x4, x1, x1         # skipped
skip2:  add  x5, x2, x2         # x5 = 14
        ld   x8, 16(x0)         # x8 = 15
loop:   add  x6, x6, x1         # x6 = 5, 10, 15
        nop
        nop
        beq  x6, x8, out
        nop
        nop
        nop
        beq  x0, x0, loop
        nop
        nop
        nop
out:    add  x9, x6, x0         # x9 = 15
done:   beq  x0, x0, done
        nop
        nop
        nop
