# Parameterized Synchronous FIFO in Verilog

This project implements a parameterized synchronous FIFO in Verilog and verifies its behavior using a structured testbench and waveform analysis.

## Project Overview

A FIFO (First-In, First-Out) is a memory structure in which the first value written is the first value read. In this project, both read and write operations are controlled by the same clock, making it a synchronous FIFO.

This design supports configurable data width and FIFO depth, along with verification of normal operation and boundary conditions.

## Features

- Parameterized data width and FIFO depth
- Circular buffer implementation using read and write pointers
- Full and empty flag generation
- Reset logic
- Simultaneous read/write handling
- Overflow and underflow protection behavior
- Waveform-based verification
- Structured Verilog testbench

## Design Files

- `src/sync_fifo.v` — FIFO design
- `tb/sync_fifo_tb.v` — Testbench

## Signals

### Inputs
- `clk` — clock
- `rst` — reset
- `wr_en` — write enable
- `rd_en` — read enable
- `data_in` — input data

### Outputs
- `data_out` — output data
- `full` — FIFO full flag
- `empty` — FIFO empty flag
- `count` — number of elements stored in the FIFO

## Design Description

The FIFO uses:
- a memory array to store data
- a write pointer to track the next write location
- a read pointer to track the next read location
- a count register to track the current number of stored elements

The design handles four main cases:
- write only
- read only
- simultaneous read and write
- idle / no operation

Full and empty conditions are derived from the `count` register.

## Verification Strategy

The testbench verifies:

- reset behavior
- single and multiple writes
- single and multiple reads
- alternating write/read operations
- full condition
- empty condition
- write attempt when full
- read attempt when empty
- simultaneous read/write behavior
- pointer wrap-around behavior

## Waveform Results

### Reset
![Reset](images/reset.png)

### Write Operation
![Write](images/write_op.png)

### Read Operation
![Read](images/read_op.png)

### Full and Empty Conditions
![Full and Empty](images/fulll_empty.png)

## Example Behavior

### Write phase
Values are written into the FIFO while `wr_en` is asserted, and `count` increases accordingly.

### Read phase
Stored values are read out in the same order they were written, demonstrating FIFO behavior.

### Full and empty flags
- `full = 1` when FIFO reaches maximum capacity
- `empty = 1` when FIFO contains no valid data

## How to Run

### EDA Playground
1. Open EDA Playground
2. Select `SystemVerilog/Verilog`
3. Select `Icarus Verilog 12.0`
4. Paste `sync_fifo.v` into the design window
5. Paste `sync_fifo_tb.v` into the testbench window
6. Enable `Open EPWave after run`
7. Run simulation


