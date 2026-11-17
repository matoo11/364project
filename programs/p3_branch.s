# p3_branch.s - beq taken, not taken, and a loop that branches backwards
# Data memory starts with 5 at address 0, 7 at address 8 and 15 at address 16.
#
# Expected at the end:
#   x3 = 12   (runs: the first beq is not taken)
#   x4 = 0    (skipped: the second beq is taken)
#   x5 = 14   (7 + 7)
#   x6 = 15   (the loop adds 5 three times)
#   x9 = 15   (copy of x6 after the loop)

        ld   x1, 0(x0)          # x1 = 5
        ld   x2, 8(x0)          # x2 = 7
        beq  x1, x2, skip1      # 5 != 7, not taken
        add  x3, x1, x2         # x3 = 12
skip1:  beq  x1, x1, skip2      # always taken
        add  x4, x1, x1         # must be skipped
skip2:  add  x5, x2, x2         # x5 = 14
        ld   x8, 16(x0)         # x8 = 15
loop:   add  x6, x6, x1         # x6 = 5, 10, 15
        beq  x6, x8, out        # leave when x6 = 15
        beq  x0, x0, loop       # go back (negative offset)
out:    add  x9, x6, x0         # x9 = 15
done:   beq  x0, x0, done       # stay here
