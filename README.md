# Modular 8-Bit ALU in Verilog

A modular 8-bit Arithmetic Logic Unit (ALU) implemented in Verilog HDL supporting **ADD**, **SUB**, **AND**, **OR**, **NOT**, and **XOR** operations with status flags (`zero`, `negative`, `carry`, `overflow`) and a self-checking testbench.

## Project Structure

```text
.
├── src/
│   ├── full_adder.v           # 1-bit full adder
│   ├── adder_subtractor_8bit.v# 8-bit structural ripple-carry adder/subtractor
│   ├── logic_unit_8bit.v      # 8-bit bitwise AND, OR, NOT, XOR unit
│   └── alu_8bit.v             # Top-level ALU with opcode mux and status flags
├── sim/
│   └── tb_alu_8bit.v          # Self-checking testbench (directed + randomized)
└── README.md
```

## Opcode Table

| `opcode` | Operation | Description |
| :---: | :---: | :--- |
| `3'b000` | `ADD` | `result = a + b` |
| `3'b001` | `SUB` | `result = a - b` (two's complement: `a + ~b + 1`) |
| `3'b010` | `AND` | `result = a & b` |
| `3'b011` | `OR`  | `result = a or b` |
| `3'b100` | `NOT` | `result = ~a` |
| `3'b101` | `XOR` | `result = a ^ b` |

## Ports & Status Flags

* **Inputs:** `a[7:0]`, `b[7:0]`, `opcode[2:0]`
* **Outputs:** `result[7:0]`
* **Flags:**
  * `zero`: `1` when `result == 8'h00`
  * `negative`: `result[7]` (sign bit)
  * `carry`: Adder carry-out for `ADD`; inverted borrow (`~borrow`, i.e., `1` when `a >= b` unsigned) for `SUB`; `0` for logic operations
  * `overflow`: Signed two's complement overflow (`carry[7] ^ carry[8]`) for `ADD`/`SUB`; `0` for logic operations

## Running Simulation (Icarus Verilog)

```bash
iverilog -o alu_sim.out src/full_adder.v src/adder_subtractor_8bit.v src/logic_unit_8bit.v src/alu_8bit.v sim/tb_alu_8bit.v
vvp alu_sim.out
```

This generates `alu_8bit.vcd` for waveform inspection (e.g., with GTKWave).
