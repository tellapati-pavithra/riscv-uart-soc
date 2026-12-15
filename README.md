
\# RISC-V CPU + UART Peripheral SoC



A small memory-mapped system-on-chip in synthesizable Verilog: a single-cycle RV32I-subset CPU, ROM, RAM and a UART joined by an address-decode bus. A program in ROM prints a message through the UART. Built and verified with open-source tools (Icarus Verilog, GTKWave, Yosys).



!\[Block diagram](docs/soc\_block\_diagram.png)



\## Memory map



| Region | Address | Notes |

|---|---|---|

| ROM | 0x0000\_0000 | 256 x 32, two read ports (instruction fetch and data) |

| RAM | 0x0001\_0000 | 256 x 32 |

| UART TX | 0x0002\_0000 | write a byte to send it |

| UART STATUS | 0x0002\_0004 | bit 0 = busy, bit 1 = rx\_full |

| UART RX | 0x0002\_0008 | read the received byte (clears rx\_full) |



\## Repository layout



&#x20;   rtl/    design files

&#x20;   tb/     self-checking testbenches

&#x20;   sim/    hex programs (simulator output is generated here)

&#x20;   synth/  Yosys script and report

&#x20;   docs/   diagram and waveform screenshots



\## Quick start (Windows)



Install Icarus Verilog (with GTKWave) and OSS CAD Suite (for Yosys).



Run every testbench:



&#x20;   run\_all.bat



Run the Hello demo:



&#x20;   iverilog -o sim\\hello.vvp rtl\\alu.v rtl\\regfile.v rtl\\immgen.v rtl\\cpu.v rtl\\bus.v rtl\\rom.v rtl\\ram.v rtl\\uart\_tx.v rtl\\uart\_rx.v rtl\\uart.v rtl\\soc.v tb\\hello\_tb.v

&#x20;   vvp sim\\hello.vvp



Expected output: `Hello from my first SoC!`



Synthesize with Yosys (from the OSS CAD Suite shell):



&#x20;   yosys -l synth\\synth.log synth\\synth\_soc.ys



\## Results



\- 13 self-checking testbenches, all passing.

\- Yosys, generic gates: 24,249 cells and 9,319 flip-flops. The RAM is 68.8% of the cells because it is built from flip-flops.



\## Waveforms



!\[UART sending the letter H](docs/uart\_letter\_H.png)



!\[CPU executing the Hello program](docs/cpu\_running.png)



\## Supported instructions



lui, auipc, jal, jalr, beq, bne, blt, bge, bltu, bgeu, lw, sw, and all register and immediate ALU instructions.



\## Limitations



\- No byte or half-word loads and stores, no CSRs, ecall or interrupts.

\- Single-cycle design, no pipeline.

\- ROM and RAM use combinational reads and synthesize to flip-flops.

\- The UART has no parity or framing-error flag and no synchronizer on rx.

\- Synthesis results are technology-independent (no timing, area or power).



\## Future work



\- A spike-counter peripheral for spiking neural network experiments.

\- Byte access and C programs, with RISC-V compliance tests.

\- A pipelined CPU with interrupts.

