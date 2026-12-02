# AXI4-Lite Slave

A SystemVerilog implementation of an AXI4-Lite slave with a
memory-mapped register bank and a self-checking testbench.

## Overview

This project implements an AXI4-Lite slave interface supporting
independent read and write channels. The design uses separate
finite-state machines (FSMs) for read and write transactions and
connects to a simple 32-bit register bank.

The testbench exercises normal transactions, independent write-channel
handshakes, response backpressure, reset behaviour, error responses,
byte strobes, and randomized register writes.

## Features

-   Separate read and write FSMs
-   Independent handling of the write-address (`AW`) and write-data
    (`W`) channels
-   Read and write response channels (`R` and `B`)
-   32-bit memory-mapped registers
-   Byte-wise write enables using `WSTRB`
-   `OKAY`, `SLVERR`, and `DECERR` response codes
-   Read-only `STATUS` register
-   Active-low asynchronous reset
-   Response stability during backpressure
-   Self-checking SystemVerilog testbench
-   Directed and randomized verification

## Register Map

  Address   Register    Access       Reset value
  --------- ----------- ------------ --------------
  `0x00`    `CONTROL`   Read/Write   `0x00000000`
  `0x04`    `CONFIG`    Read/Write   `0x00000000`
  `0x08`    `STATUS`    Read-only    `0x00000001`
  `0x0C`    `DATA`      Read/Write   `0x00000000`

Writes to `STATUS` are rejected with `SLVERR`. Accesses to unmapped or
unaligned addresses are rejected with `DECERR`.

## AXI4-Lite Response Codes

  -----------------------------------------------------------------------
  Response                Code                    Meaning in this design
  ----------------------- ----------------------- -----------------------
  `OKAY`                  `2'b00`                 Successful access

  `SLVERR`                `2'b10`                 Write attempted on the
                                                  read-only `STATUS`
                                                  register

  `DECERR`                `2'b11`                 Unmapped or unaligned
                                                  address
  -----------------------------------------------------------------------

## Repository Structure

``` text
axi4_lite/
├── rtl/
│   └── axi4_lite_slave.sv
├── tb/
│   └── tb_axi4_lite_slave.sv
├── sim/
│   ├── Makefile
│   └── logs/
│       └── simulation.log
└── docs/
    └── AXI4_Lite_Slave_Diagram.pdf
```

## Requirements

-   Icarus Verilog with SystemVerilog support
-   GNU Make
-   A Linux environment, or Windows Subsystem for Linux (WSL)

The provided Makefile invokes Icarus Verilog using the `-g2012` option.

## Run the Simulation

Clone the repository:

``` bash
git clone https://github.com/wasihaider-ee/axi4_lite_slave.git
cd axi4_lite_slave
```

Run the testbench:

``` bash
cd sim
make clean
make test
```

The Makefile compiles the RTL and testbench, runs the simulation, and
appends the simulation output to `sim/logs/simulation.log`.

To compile without running the simulation:

``` bash
make build
```

To run an already-built simulation executable:

``` bash
make run
```

## Verification

The self-checking testbench includes checks for:

-   Basic register reads and writes
-   Address-first (`AW` before `W`) and data-first (`W` before `AW`)
    write handshakes
-   Read and write response backpressure
-   Simultaneous read and write activity
-   Reset during pending read and write responses
-   Back-to-back transactions
-   Individual and multiple-byte `WSTRB` patterns
-   Writes to the read-only `STATUS` register
-   Unmapped and unaligned address accesses
-   Blocking new read/write transactions while a response is pending
-   Randomized writes to writable registers followed by readback checks

### Latest Simulation Result

The latest reported regression run completed with:

``` text
Total checks : 459
Errors found : 0
RESULT: ALL TESTS PASSED
```

This result describes the tested scenarios; it is not a formal proof of
complete AXI4-Lite protocol compliance.

## Architecture Diagram

See
[`docs/AXI4_Lite_Slave_Diagram.pdf`](docs/AXI4_Lite_Slave_Diagram.pdf)
for the design diagram.

## License

No license has been specified for this repository. Unless a license is
added, the project should be treated as all rights reserved.
