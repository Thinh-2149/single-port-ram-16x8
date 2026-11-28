# 16×8 Synchronous Single-Port RAM in SystemVerilog

[Open the interactive lab on GitHub Pages](https://thinh-2149.github.io/systemverilog-single-port-ram/)

Select a memory address, queue a read or write, and observe what changes on the rising edge.

## Behavior

A rising clock edge performs one operation at the selected address. On a write, the selected byte changes and the read output holds its previous value. On a read, the selected byte is registered to the output. Unwritten bytes and the initial read output are unspecified.

| Signal | Direction | Meaning |
| --- | --- | --- |
| clk | in | Rising-edge clock |
| write_enable | in | 1 to write, 0 to read |
| address | in | 4-bit word address |
| write_data | in | Input byte |
| read_data | out | Registered output byte |

```mermaid
flowchart LR
  A[Address and write control] --> M[16-byte memory]
  D[Write data] --> M
  M --> R[Registered read output]
```

## Interactive demo

Open the included `preview.html` in a modern browser. It runs offline and is labeled as a reference-model preview.

Try Read latency, Write holds output and Address isolation. In the memory grid, XX denotes an unspecified byte. Select Inspect verification trace to see the last clocks of the recorded test sequence.

## Verify the RTL and build the demo

With Icarus Verilog, Yosys and Node.js installed, run these commands from the repository root.

```sh
iverilog -g2012 -s test -o simulation rtl.sv test.sv
vvp simulation
yosys -p 'read_verilog -sv rtl.sv; synth -top circuit; check -assert; stat'
node build.cjs
```

The testbench covers all 16 addresses, read latency, write-hold, and address isolation. It writes vectors.json and trace.vcd. The builder compares every exported sample with the reference model before creating dist/index.html. GitHub Pages can deploy that artifact when configured to use GitHub Actions. The workflow also retains the simulation vectors, VCD and synthesis log.
