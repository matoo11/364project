# p1_alu_pipe.s - p1_alu.s for the pipeline.
# No forwarding: an instruction can read a register 3 slots after the one that
# writes it (the write happens in the first half of WB, the read in ID), so
# 2 nops go between them. Same expected values as p1_alu.s.

        ld   x1, 0(x0)
        ld   x2, 8(x0)
        nop
        nop                     # x2 is ready for the next instruction
        add  x3, x1, x2
        sub  x4, x1, x2
        and  x5, x1, x2
        or   x6, x1, x2
        sub  x7, x2, x1
done:   beq  x0, x0, done        # stop here
        nop
        nop
        nop
