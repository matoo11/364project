# p2_mem.s - loads and stores (ld, sd), also with a negative offset
# Data memory starts with 5 at address 0 and 7 at address 8.
#
# Expected at the end:
#   x3 = 12   (5 + 7)
#   x4 = 12   (loaded back from address 16)
#   x5 = 5    (loaded back from address 24)
#   x7 = 24   (12 + 12, used as a base address)
#   x6 = 7    (ld from -16(x7) = address 8)
#   memory: address 16 = 12, address 24 = 5

        ld   x1, 0(x0)
        ld   x2, 8(x0)
        add  x3, x1, x2
        sd   x3, 16(x0)
        ld   x4, 16(x0)
        sd   x1, 24(x0)
        ld   x5, 24(x0)
        add  x7, x3, x3
        ld   x6, -16(x7)
done:   beq  x0, x0, done        # stop here
