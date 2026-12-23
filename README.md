# AES-128 on a Basys 3 FPGA with UART / PuTTY Control

An AES-128 (FIPS-197) encryption and decryption core in Verilog, running on a Digilent Basys 3 (Xilinx Artix-7) board. A key and a plain text are typed into PuTTY on the PC and sent to the board over UART. The board encrypts the plain text, decrypts the cipher text again, and prints both results back to PuTTY.

Follow-on to my masters project (COMPE 798) at San Diego State University, [AES128-UVM-DPI-Verification](https://github.com/Rohini-Panikara/AES128-UVM-DPI-Verification): this time the AES-128 runs as Verilog RTL on real hardware.

## Repository layout

```
rtl/            AES-128 core (Verilog)
  AES_TOP.v             encryption + decryption, cipher text goes straight into decryption
  encryption.v          key expansion + 10 rounds
  decryption.v          inverse rounds with the same key
  key_expasion.v        round keys
  round.v               one encryption round
  last_round.v          final round (no MixColumns)
  sub_bytes.v, sbox.v, shift_rows.v, mix_column.v
                        the four AES steps
  inverse_*.v           the inverse steps used by decryption
board/          Basys 3 top level
  aes_uart_top.v        UART + 64-byte RX FIFO + control FSM + LEDs around AES_TOP
  uart_rx.v             UART receiver, 8N1, 2-flip-flop synchronizer
  uart_tx.v             UART transmitter, 8N1
  CONSTRAINT_FILE.xdc   Basys 3 pins: 100 MHz clock, btnC, UART, 16 LEDs
sim/
  tb_aes_uart_top.v     testbench that plays the part of PuTTY
docs/
  architecture.vsdx     architecture diagram (Microsoft Visio)
  architecture.png      same diagram as an image
results/
  tb_output.txt         testbench output: ALL TESTS PASSED
  screenshots/          Vivado simulation, board running the design
build.tcl       creates the Vivado project and builds the bitstream
```

## Architecture

![AES-128 on a Basys 3: how the parts connect](docs/architecture.png)

Editable Microsoft Visio version: [`docs/architecture.vsdx`](docs/architecture.vsdx)

Each input flows PuTTY → USB-UART chip → `uart_rx` → RX FIFO → control FSM → `AES_TOP` → control FSM → `uart_tx` → PuTTY. The control FSM turns the 32 typed hex characters into a 128-bit key or plain text, and turns the 128-bit results back into hex text.

| | Block | Files |
|---|---|---|
| 1 | **AES core** | `rtl/AES_TOP.v`, `encryption.v`, `decryption.v` and the round building blocks |
| 2 | **UART** | `board/uart_rx.v`, `board/uart_tx.v` (100 MHz / 115200 = 868 clocks per bit) |
| 3 | **Top level** | `board/aes_uart_top.v`: reset synchronizer, 64-byte RX FIFO, control FSM, LEDs |
| 4 | **Pins** | `board/CONSTRAINT_FILE.xdc` |
| 5 | **Simulation** | `sim/tb_aes_uart_top.v` |

**Control FSM**: PRINT → GET KEY → GET PT → WAIT → SEND HEX. Only `0-9 a-f A-F` are accepted and echoed back; spaces and Enter are ignored. The FIFO keeps characters that arrive while the board is still printing, so a key can be pasted in one go.

**Timing**: the AES core is pipelined and has no start or done signal. The cipher text is valid 41 clocks after the inputs settle, and the decrypted text after 52 clocks. The top level holds the key and plain text steady, waits 1,024 clocks (about 10 µs), then reads both results.

**PuTTY session**
```
AES-128 ON BASYS 3
KEY: 000102030405060708090a0b0c0d0e0f
PT : 00112233445566778899aabbccddeeff
CT : 69c4e0d86a7b0430d8cdb78070b4c55a
DEC: 00112233445566778899aabbccddeeff
KEY:
```

**LEDs**

| LED | Meaning |
|---|---|
| LD0 | waiting for the key |
| LD1 | waiting for the plain text |
| LD2 | AES running |
| LD3 | result printed |
| LD4 | decryption check passed (DEC = PT) |
| LD8–LD15 | last byte of the cipher text |
| btnC | reset |

## How to run

**1. Simulate (Vivado or Icarus Verilog)**

In Vivado, set `tb_aes_uart_top` as the simulation top, run the behavioral simulation and click **Run All** (about 570 µs of simulated time). Or with Icarus Verilog:
```bash
iverilog -g2012 -o tb.vvp sim/tb_aes_uart_top.v board/*.v rtl/*.v
vvp tb.vvp
```
The testbench sends two FIPS-197 vectors over UART at 16 clocks per bit (to keep the simulation short), checks the cipher text and the decrypted text, and prints `ALL TESTS PASSED` or `TEST FAILED`.

**2. Build the bitstream (Vivado 2023.1)**
```
vivado -mode batch -source build.tcl
```
Or in the GUI: create a project for part `xc7a35tcpg236-1`, add `rtl/` and `board/` as design sources, `board/CONSTRAINT_FILE.xdc` as the constraint, set `aes_uart_top` as top, then **Generate Bitstream**.

**3. Program the board and open PuTTY**

Program the Basys 3 from the Hardware Manager, then open PuTTY:

| Setting | Value |
|---|---|
| Connection type | Serial |
| Serial line | the board's COM port (Device Manager → Ports) |
| Speed | 115200 |
| Data bits / Stop bits / Parity | 8 / 1 / None |
| Flow control | None |

Press **btnC**, then type or paste a key and a plain text as 32 hex characters each.

## Results so far

- Simulation: both FIPS-197 vectors pass, cipher text and decrypted text, `ALL TESTS PASSED (0 errors)` ([`results/tb_output.txt`](results/tb_output.txt)).

| FIPS-197 | Key | Plain text | Cipher text |
|---|---|---|---|
| C.1 | `000102030405060708090a0b0c0d0e0f` | `00112233445566778899aabbccddeeff` | `69c4e0d86a7b0430d8cdb78070b4c55a` |
| B | `2b7e151628aed2a6abf7158809cf4f3c` | `3243f6a8885a308d313198a2e0370734` | `3925841d02dc09fbdc118597196a0b32` |

- Board: bitstream built and running on the Basys 3. In the photo, LD3 (result printed) and LD4 (decryption check passed) are on, and LD8–LD15 show `0x32`, the last byte of the FIPS-197 B cipher text.

<img src="results/screenshots/basys3_board.jpg" alt="Basys 3 running the design" width="420">

Vivado behavioral simulation: [`results/screenshots/vivado_simulation.jpg`](results/screenshots/vivado_simulation.jpg)

## Status

The design runs on the board at 100 MHz with the UART at 115200 baud. The AES core has no start/done handshake, so the top level uses a fixed wait of 1,024 clocks before it reads the results.
