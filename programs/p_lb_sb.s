# p_lb_sb.s - lb and sb (bonus, group 2), for the pipeline (2 nops before a register is used)
# Address 32 starts as 0.
#
# Expected at the end:
#   x3 = -2         (lb sign-extends the byte 0xFE)
#   x4 = 65         (0x41)
#   x5 = 0x41FE00   (ld of the whole doubleword: only bytes 1 and 2 were changed)
#   x6 = 5          (lb of byte 0 of address 0, which holds 5)

        addi x1, x0, -2         # low byte 0xFE
        addi x2, x0, 0x41
        nop
        nop
        sb   x1, 33(x0)         # byte 1 of address 32
        sb   x2, 34(x0)         # byte 2 of address 32
        lb   x3, 33(x0)
        lb   x4, 34(x0)
        ld   x5, 32(x0)
        lb   x6, 0(x0)
done:   beq  x0, x0, done        # stop here
        nop
        nop
        nop
