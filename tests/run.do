# Compile the whole design and run one testbench.
#
# In ModelSim: File > Change Directory... and pick the 364project folder, then type
#     do tests/run.do tb_mux2
# (put the testbench name you want instead of tb_mux2)

if {$argc < 1} {
    echo "which testbench? example: do tests/run.do tb_alu"
    return
}
set tb $1

# make the work library only the first time
if {![file exists work]} {
    vlib work
}
vmap work work

# the packages go first because the other files use them
vcom -93 -work work design/riscv_pkg.vhd
vcom -93 -work work design/programs_pkg.vhd
foreach f [lsort [glob design/*.vhd]] {
    if {[string match "*_pkg.vhd" $f] == 0} {
        vcom -93 -work work $f
    }
}
vcom -93 -work work tests/$tb.vhd

vsim -t ns work.$tb
add wave -radix hex /$tb/*
run -all
wave zoom full
