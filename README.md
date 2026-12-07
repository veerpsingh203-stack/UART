# UART Implementation in Verilog HDL

A UART (Universal Asynchronous Receiver/Transmitter) echo system for an FPGA, written in Verilog. It receives bytes from a PC at **115200 baud (8N1)**, shows each byte as a two-digit hexadecimal number on the seven-segment display, and sends the same byte back to the PC.

**Course project** — Indian Institute of Technology Bhubaneswar
**Authors:** Veer Pratap Singh (25EC01051), P. Ram Charan (25EC01028)
**Course Professor:** Dr. Srinivas Boppu
**Target board:** Digilent Basys 3 (100 MHz clock)

## How it works

1. The PC sends a byte through the USB-UART bridge to the FPGA pin `RsRx`.
2. `uart_rx` samples the line at the centre of each bit and raises `rx_done` when a valid byte arrives.
3. `uart_top` stores the byte, which is shown on the two rightmost display digits (for example, `A` shows `41`).
4. If the transmitter is idle, `uart_top` passes the byte to `uart_tx`, which sends it back on `RsTx`.

Frame format: 1 start bit, 8 data bits (LSB first), no parity, 1 stop bit. With a 100 MHz clock and 115200 baud, `CLKS_PER_BIT = 868`.

## Files

| File | Module | Purpose |
|------|--------|---------|
| `uart_top.v` | `uart_top` | Top level. Connects all modules, stores the received byte and starts the echo |
| `uart_rx.v` | `uart_rx` | Receiver FSM with mid-bit sampling and start/stop-bit checks |
| `uart_tx.v` | `uart_tx` | Transmitter FSM with `wr_en` / `busy` handshake |
| `baud_gen.v` | `baud_gen` | Counter that produces one tick per bit period |
| `uart_display.v` | `uart_display` | Refresh counter that multiplexes the two display digits |
| `seven_seg.v` | `seven_seg` | Hex digit to seven-segment decoder (active-low) |
| `uart_tb.v` | `uart_tb` | Testbench: sends 3 bytes and checks the echo |

Module hierarchy:

```
uart_top
├── uart_rx
├── uart_tx
│   └── baud_gen
└── uart_display
    └── seven_seg
```

## Ports of `uart_top`

| Port | Direction | Description |
|------|-----------|-------------|
| `clk` | Input | 100 MHz system clock |
| `rst` | Input | Synchronous reset, active-high |
| `RsRx` | Input | Serial data from the PC |
| `RsTx` | Output | Serial data to the PC |
| `seg[6:0]` | Output | Segment cathodes, active-low (bit 6 = a, bit 0 = g) |
| `dp` | Output | Decimal point, held at 1 (off) |
| `an[3:0]` | Output | Digit anodes, active-low (only AN0 and AN1 are used) |

To use a different clock or baud rate, override the `CLKS_PER_BIT` parameter in `uart_top`.

## Simulation (Icarus Verilog)

From the folder containing the source files:

```bash
iverilog -g2005 -o sim uart_tb.v uart_top.v uart_rx.v uart_tx.v baud_gen.v uart_display.v seven_seg.v
vvp sim
```

Expected output:

```
PASS: Sent = 0x41, Echoed = 0x41
PASS: Sent = 0x5a, Echoed = 0x5a
PASS: Sent = 0x3c, Echoed = 0x3c
Simulation finished.
```

## Running on the Basys 3

1. Create a Vivado project, add all `.v` files except `uart_tb.v`, and set `uart_top` as the top module.
2. Add a constraints file with the Basys 3 pin assignments (see Appendix A of the report). Key pins: `clk` = W5, `rst` = U18 (centre button), `RsRx` = B18, `RsTx` = A18.
3. Run synthesis, implementation and bitstream generation, then program the board.
4. Open a serial terminal (PuTTY, Tera Term, minicom) on the board's COM port: **115200 baud, 8 data bits, no parity, 1 stop bit, no flow control**. Turn local echo off.
5. Type `A`. The terminal should print `A` and the display should show `41`.
6. Press the reset button. The display returns to `00`.

## Known limitation

A byte that arrives while a previous echo is still being transmitted is shown on the display but not echoed. This only happens for continuous input with no gap between bytes, and can be fixed with a one-byte buffer. Also, `RsRx` is read without a two-flip-flop synchroniser, which usually works but is not best practice.

## Report

The full project report (theory, state diagrams, timing analysis, source code and simulation output) is included as `UART_REPORT.pdf`.
