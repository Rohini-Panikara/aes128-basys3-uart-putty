# AES-128 on a Basys 3 FPGA, controlled from PuTTY over UART

An AES-128 encryption and decryption core in Verilog, running on a Digilent Basys 3 (Xilinx Artix-7) board. You type a key and a plaintext in PuTTY. The board encrypts the plaintext, decrypts the result again, and prints both back to the PuTTY window.

![Basys 3 board running the design](docs/images/basys3_board.jpg)

## What it looks like in PuTTY

```
AES-128 ON BASYS 3
KEY: 000102030405060708090a0b0c0d0e0f
PT : 00112233445566778899aabbccddeeff
CT : 69c4e0d86a7b0430d8cdb78070b4c55a
DEC: 00112233445566778899aabbccddeeff
KEY:
```

- You type (or paste) the key and the plaintext as 32 hex characters each.
- `CT` is the cipher text from the encryption core.
- `DEC` is that cipher text decrypted again. It must equal `PT`.
- The board then waits for the next key.

## How it works

```
PuTTY (PC) ──USB──► USB-UART chip on Basys 3 ──► FPGA
                                                   │
   uart_rx ─► 64-byte FIFO ─► control FSM (hex ─► 128-bit key / plaintext)
                                   │
                                AES_TOP: encryption ─► decryption
                                   │
   uart_tx ◄─ control FSM (128-bit results ─► hex text) ◄┘
PuTTY (PC) ◄──USB── USB-UART chip ◄──────────────────────┘
```

| Block | File | What it does |
|---|---|---|
| AES core | `rtl/aes/` | `AES_TOP` connects the encryption core to the decryption core: the cipher text goes straight into decryption with the same key. Includes key expansion, S-box and inverse S-box, ShiftRows, MixColumns and their inverses. |
| Board top level | `rtl/board/aes_uart_top.v` | Reset synchronizer, UART, a 64-byte receive FIFO (so a pasted key isn't lost while the board is printing), the hex parser, the control state machine and the LEDs. |
| UART | `rtl/board/uart_rx.v`, `uart_tx.v` | 8N1 at 115200 baud. 100 MHz / 115200 = 868 clocks per bit. |
| Testbench | `sim/tb_aes_uart_top.v` | Acts like PuTTY: sends the key and plaintext over UART, captures what the board sends back, and checks it. |
| Constraints | `constraints/CONSTRAINT_FILE.xdc` | Basys 3 pins for the clock, reset button, UART and LEDs. |

**Timing.** The AES core is pipelined and has no start or done signal. The cipher text is valid 41 clocks after the inputs settle, and the decrypted text 52 clocks after. The top level holds the key and plaintext steady, waits 1,024 clocks (about 10 µs, far more than needed), then reads both results.

## LEDs

| LED | Meaning |
|---|---|
| LD0 | Waiting for the key |
| LD1 | Waiting for the plaintext |
| LD2 | AES running |
| LD3 | Result printed |
| LD4 | Decryption check passed (DEC = PT) |
| LD8–LD15 | Last byte of the cipher text |
| btnC | Reset |

In the photo above, LD3 and LD4 are on, and LD8–LD15 show `0x32`, the last byte of the FIPS-197 Appendix B cipher text (`...196a0b32`).

## Test vectors

Both come from the AES standard, FIPS-197:

| Vector | Key | Plaintext | Expected cipher text |
|---|---|---|---|
| Appendix C.1 | `000102030405060708090a0b0c0d0e0f` | `00112233445566778899aabbccddeeff` | `69c4e0d86a7b0430d8cdb78070b4c55a` |
| Appendix B | `2b7e151628aed2a6abf7158809cf4f3c` | `3243f6a8885a308d313198a2e0370734` | `3925841d02dc09fbdc118597196a0b32` |

## Simulation

![Vivado behavioral simulation](docs/images/vivado_simulation.jpg)

`sim/tb_aes_uart_top.v` sends both vectors over UART, including a space and an Enter between key and plaintext (which the board ignores), and Appendix B in upper-case hex to test the parser. For each vector it checks the cipher text and the decrypted text, then prints `ALL TESTS PASSED` or `TEST FAILED`.

To keep the simulation short, the testbench runs the UART at 16 clocks per bit instead of 868.

**Result:**

```
   >> PASS: ciphertext = 69c4e0d86a7b0430d8cdb78070b4c55a
   >> PASS: decrypted  = 00112233445566778899aabbccddeeff
   >> PASS: ciphertext = 3925841d02dc09fbdc118597196a0b32
   >> PASS: decrypted  = 3243f6a8885a308d313198a2e0370734

==== ALL TESTS PASSED (0 errors) ====
```

**In Vivado:** set `tb_aes_uart_top` as the simulation top, then **Run Simulation → Run Behavioral Simulation**, and click **Run All**. The test takes about 570 µs of simulated time.

**With Icarus Verilog:**

```
iverilog -g2012 -o tb.vvp sim/tb_aes_uart_top.v rtl/board/*.v rtl/aes/*.v
vvp tb.vvp
```

## Build and run on the board

**Tools:** Vivado 2023.1, a Basys 3 board (XC7A35T-1CPG236C), PuTTY.

**Build the bitstream.** Either run the script from this folder:

```
vivado -mode batch -source build.tcl
```

or do it by hand in Vivado:
1. Create a project for part `xc7a35tcpg236-1`.
2. Add everything in `rtl/aes/` and `rtl/board/` as design sources, `sim/tb_aes_uart_top.v` as a simulation source, and `constraints/CONSTRAINT_FILE.xdc` as a constraint.
3. Set `aes_uart_top` as the top module.
4. Click **Generate Bitstream**.

**Program the board.** Open the Hardware Manager, connect to the Basys 3 and program it with the `.bit` file.

**Connect PuTTY.**

| Setting | Value |
|---|---|
| Connection type | Serial |
| Serial line | The board's COM port (Device Manager → Ports) |
| Speed | 115200 |
| Data bits / Stop bits / Parity | 8 / 1 / None |
| Flow control | None |

Press **btnC** to reset. The banner appears; type or paste a key, then a plaintext. Only `0-9`, `a-f` and `A-F` are accepted; spaces and Enter are ignored. Each character you type is echoed back.

## Repository layout

```
rtl/aes/        AES-128 encryption and decryption core
rtl/board/      Basys 3 top level and UART
sim/            Testbench
constraints/    Basys 3 pin constraints
docs/images/    Board photo and simulation screenshot
build.tcl       Creates the Vivado project and builds the bitstream
```

## Author

Rohini Panikara, M.S. Computer Engineering, San Diego State University
