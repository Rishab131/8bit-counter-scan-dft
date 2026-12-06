# Synthesis and scan notes

The lab archive records Cadence Genus 23.11-s100_1 and a synthesis reporting corner of 0.90 V at 125 °C. The target clock was 10 ns (100 MHz), with a 5 ns high phase, 0.1 ns clock transition, and 0.01 ns uncertainty. The lab also specified 1 ns maximum external delay for the reset input and count outputs. These are workflow inputs, not demonstrated limits of a fabricated device.

A normal lab flow loads the authorized Liberty library, reads and elaborates `counter`, applies timing constraints, synthesizes/maps the netlist, and runs the DFT rule check after identifying the test clock, reset, and test controls. After scan conversion, verify the connected chain rather than assuming eight scannable registers automatically make one serial chain.

The recorded chain used the rising edge of `clk`. `scan_in` connects to the first stage, bits 0 through 7 form the reported order, and the final stage drives `scan_out`. Reset must be inactive during shifts. The public RTL itself has no scan ports: those belong to the reported mapped implementation.

The original lab generated a mapped netlist, SDF, SDC, ScanDEF and handoff scripts. None of those library-dependent artifacts are necessary to run the portable RTL testbench. The public package does not include the Cadence classroom database, vendor libraries, grading materials, raw logs, internal paths, or generated netlists.

A future test could separately check scan-shift and functional-capture behavior on a reproducible scan implementation and compare matched timing paths at the same corner. That is beyond the archived evidence in this release.
