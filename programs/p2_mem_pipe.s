# p2_mem_pipe.s - p2_mem.s for the pipeline (2 nops before a register is used).
# Same expected values as p2_mem.s.

        ld   x1, 0(x0)
        ld   x2, 8(x0)
        nop
        nop
        add  x3, x1, x2
        nop
        nop
        sd   x3, 16(x0)         # needs x3
        ld   x4, 16(x0)         # memory is in order, no nop needed
        sd   x1, 24(x0)
        ld   x5, 24(x0)
        add  x7, x3, x3
        nop
        nop
        ld   x6, -16(x7)        # needs x7
done:   beq  x0, x0, done        # stop here
        nop
        nop
        nop
