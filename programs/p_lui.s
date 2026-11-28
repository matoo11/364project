# p_lui.s - lui (bonus, group 1), for the pipeline (2 nops before a register is used)
#
# Expected at the end:
#   x1 = 0x12345000
#   x2 = 0xFFFFFFFFFFFFF000   (the upper bits are sign-extended on RV64)
#   x3 = 0x12345678           (lui + addi build a full 32-bit constant)
#   x4 = 0x12344000           (x1 + x2 = x1 - 0x1000)

        lui  x1, 0x12345
        lui  x2, 0xFFFFF
        nop
        nop
        addi x3, x1, 0x678
        add  x4, x1, x2
done:   beq  x0, x0, done        # stop here
        nop
        nop
        nop
