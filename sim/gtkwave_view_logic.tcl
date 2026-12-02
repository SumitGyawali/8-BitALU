# GTKWave Tcl script to load ALU signals and view logic & XOR operations (140 - 240 ns)
set sigs [list \
    "tb_alu_8bit.opcode\[2:0\]" \
    "tb_alu_8bit.a\[7:0\]" \
    "tb_alu_8bit.b\[7:0\]" \
    "tb_alu_8bit.result\[7:0\]" \
    "tb_alu_8bit.zero" \
    "tb_alu_8bit.negative" \
    "tb_alu_8bit.carry" \
    "tb_alu_8bit.overflow" \
    "tb_alu_8bit.dut.arith_result\[7:0\]" \
    "tb_alu_8bit.dut.logic_result\[7:0\]" \
]

gtkwave::addSignalsFromList $sigs
gtkwave::setZoomRangeTimes 140000 240000
