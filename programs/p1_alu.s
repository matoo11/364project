# p1_alu.s - R-type instructions: add, sub, and, or
# Data memory starts with 5 at address 0 and 7 at address 8.
#
# Expected at the end:
#   x1 = 5   x2 = 7
#   x3 = 12  (5 + 7)
#   x4 = -2  (5 - 7) = 0xFFFFFFFFFFFFFFFE
#   x5 = 5   (5 and 7)
#   x6 = 7   (5 or 7)
#   x7 = 2   (7 - 5)

        ld   x1, 0(x0)
        ld   x2, 8(x0)
        add  x3, x1, x2
        sub  x4, x1, x2
        and  x5, x1, x2
        or   x6, x1, x2
        sub  x7, x2, x1
done:   beq  x0, x0, done        # stop here
