# 8-bit counter: RTL simulation and scan-chain DFT

An enabled 8-bit counter used to demonstrate how a simple synchronous design moves from functional RTL through synthesis and muxed-scan insertion. The project separates the behavior anyone can simulate from the library-dependent results recorded in Cadence Genus.

[Design and waveform](#design-and-waveform) · [Scan architecture](#scan-architecture) · [Results](#recorded-synthesis-results) · [Run locally](#run-the-functional-simulation)

## Design and waveform

| Signal | Role |
| --- | --- |
| `clk` | Counter updates on the rising edge |
| `rst` | Active-high asynchronous reset; overrides enable |
| `en` | High: increment by one. Low: hold the current value |
| `count[7:0]` | Counter state and output; wraps modulo 256 |

![Four timing traces showing clock, reset, enable and count over the archived 260 ns functional simulation](docs/images/functional-waveform.png)

The [original RTL](rtl/counter.v) uses nonblocking assignments. The [testbench](tb/tb_counter.v) runs a 10 ns clock and applies reset, hold, count, pause and resume. In the recorded run, count holds at 10 during the pause, reaches 14 before the second reset, clears when reset is asserted, and ends at 3 after reset is released. The figure is redrawn from the [archived VCD](evidence/counter-functional.vcd), with identifying tool metadata removed. The recorded waveform demonstrates those cases; wraparound follows from the 8-bit RTL but is not exercised in the 260 ns trace.

## Scan architecture

![Scan input through Q0 to Q7 and out to scan output](docs/images/scan-chain.svg)

A muxed-scan register selects between its normal next-state input and a serial scan input. With **SE = 0**, the functional data path is selected; with **SE = 1**, test data shifts on the rising edge of `clk` while reset is inactive. The reported implementation connects all eight state bits in order, from `count_reg[0]` to `count_reg[7]`, exposing `scan_in`, `scan_out`, and active-high `SE`.

| Flow stage | What it checks or produces |
| --- | --- |
| Functional RTL simulation | Reset priority, enable/hold, and resumed counting |
| Synthesis and constraints | Elaborate the counter and map it to an authorized target library under a 10 ns clock |
| DFT rule check | Check whether clocks and resets can support scan; the recorded run reports **0 violations** and **8 of 8 registers scannable** |
| Scan insertion | Replace/map the sequential cells and stitch one eight-stage chain |
| ATPG handoff | The lab generated setup artifacts for downstream automatic test pattern generation; completed patterns and fault coverage were not established |

## Recorded synthesis results

These are observations from the archived Genus run, not results of the portable RTL simulation.

| Metric | Pre-DFT-labelled report | Post-DFT report | Difference |
| --- | ---: | ---: | ---: |
| Mapped leaf cells | 34 | 36 | +2 |
| Total cell area (library report units) | 87.210 | 104.310 | +19.6% |
| Clock constraint | 10 ns | 10 ns | Same |
| Reported setup slack | 8.656 ns | 8.502 ns | −0.154 ns |

The two timing reports compare different endpoints, and the baseline report already references a scan-capable cell. Treat these numbers as a comparison between two recorded reporting states, not a controlled estimate of the cost of scan insertion. Positive slack here is reported synthesis timing, not post-layout timing signoff. Scannability is not fault coverage.

## Run the functional simulation

From the repo root with Icarus Verilog installed:

```sh
mkdir -p build
iverilog -g2012 -s tb_counter -o build/tb_counter rtl/counter.v tb/tb_counter.v
cd build
vvp tb_counter
```

The testbench writes `counter_wave.vcd` in that directory. Open it in a VCD viewer, or inspect the saved trace under `evidence/` without rerunning the simulator. This is a functional stimulus testbench, not a full self-checking verification suite.

### Repository guide

| Path | Contents |
| --- | --- |
| [rtl/](rtl/) | Original synthesizable Verilog counter |
| [tb/](tb/) | Original stimulus and VCD-dumping testbench |
| [evidence/](evidence/) | Archived signal trace, with date and tool header removed |
| [docs/images/](docs/images/) | Waveform redraw and scan-order diagram |
| [docs/flow-notes.md](docs/flow-notes.md) | Original run settings, interpretation, and public release scope |

The public package excludes Cadence training libraries and PDK files, lab-machine paths and logs, coursework documents with registration details, and library-dependent generated deliverables. To reproduce the original synthesis and scan flow, use separately authorized tools and technology files. This repository does not redistribute them.
