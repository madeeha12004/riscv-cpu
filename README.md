# RV32I RISC-V CPU

A 32-bit RISC-V processor implementation developed from scratch using SystemVerilog.

## Features

- Modular RTL architecture with separate datapath and control logic.
- 32-bit ALU supporting arithmetic, logical, comparison, and shift operations.
- 32 × 32-bit register file with two read ports and one write port.
- Instruction decoding and immediate generation for RV32I formats.
- Load/store operations with byte-addressable data memory.
- Conditional branches and jump instructions (JAL and JALR).
- Illegal instruction detection and suppression of invalid instruction side effects.
- Automated simulation regression and Yosys synthesis flow.

## Verification

- 41 SystemVerilog testbenches passing.
- Integrated CPU testbench: 8/8 checks passed.
- Simulation performed using Icarus Verilog.
- Waveform inspection using GTKWave.
- Generic synthesis completed successfully using Yosys.

## Build and Test

**Requirements:** Icarus Verilog, GTKWave, and Yosys.

Run the simulation regression:

```bash
bash scripts/run_regression.sh
```

Run synthesis:

```bash
yosys -s synth/synth.ys
```

## Project Structure

```text
riscv-cpu/
├── rtl/        # SystemVerilog hardware modules
├── tb/         # Simulation testbenches
├── scripts/    # Regression automation
├── synth/      # Yosys synthesis scripts
└── sim/        # Simulation outputs
```

## Tools

SystemVerilog · Icarus Verilog · GTKWave · Verilator · Yosys · Git

## Future Work

- Complete remaining RV32I instructions and architectural features.
- Implement exception and trap handling.
- Add instruction memory initialization and program loading.
- Perform FPGA-targeted synthesis and timing analysis.