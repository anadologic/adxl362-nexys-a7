# adxl362-nexys-a7

VHDL design for the Nexys A7 100T that reads the on-board ADXL362 accelerometer over SPI and sends X/Y/Z samples to a PC over UART.

The PC sends a UART command packet to start or stop sampling. When sampling is enabled, the FPGA reads the ADXL362 periodically and transmits three bytes: X, Y, and Z.

## Hardware

- Board: Digilent Nexys A7 100T
- FPGA part: `xc7a100tcsg324-1`
- Clock: 100 MHz board clock
- UART baud rate: 115200
- SPI clock: 1 MHz
- Top module: `adxl362_top`

## Repository Layout

- `rtl/`: VHDL source files
- `constraint/constr.xdc`: Nexys A7 100T pin constraints
- `vivado/build.tcl`: Vivado project, synthesis, implementation, and bitstream script
- `vivado/build_bitstream.bat`: Windows batch wrapper for Vivado 2023.1
- `vivado/program.tcl`: Hardware-manager programming script
- `vivado/program.bat`: Windows batch wrapper for programming the board

## Design Overview

`adxl362_top.vhd` connects three main blocks:

- `command_read`: receives UART command packets and generates start/stop pulses
- `adxl362_wrapper`: initializes and reads the ADXL362 through `spi_master`
- `data_xmit`: transmits valid accelerometer samples over UART

Data path:

```text
UART RX -> command_read -> adxl362_wrapper -> data_xmit -> UART TX
                         -> SPI pins to ADXL362
```

## UART Commands

Commands are three bytes:

```text
HEADER COMMAND FOOTER
```

Defined in `rtl/periph_pkg.vhd`:

| Byte | Value |
| --- | --- |
| Header | `0xBA` |
| Footer | `0xAE` |
| Start accelerometer | `0xA0` |
| Stop accelerometer | `0xA1` |

Start sampling:

```text
BA A0 AE
```

Stop sampling:

```text
BA A1 AE
```

Each valid accelerometer sample is transmitted as:

```text
X Y Z
```

where each axis is one 8-bit byte read from the ADXL362 XDATA, YDATA, and ZDATA registers.

## Build Bitstream

The scripts expect Vivado at:

```bat
F:\Xilinx\Vivado\2023.1
```

From the repository root:

```bat
vivado\build_bitstream.bat
```

The generated bitstream is copied to:

```text
vivado/adxl362_top.bit
```

Vivado intermediate output is generated under `vivado/build/` and is ignored by git.

## Program FPGA

Connect and power the Nexys A7 100T, then run:

```bat
vivado\program.bat
```

The programming script uses `vivado/adxl362_top.bit` and programs the first detected `xc7a100t` device.

## Pin Constraints

The active top-level ports are constrained in `constraint/constr.xdc`:

| Top port | Board signal |
| --- | --- |
| `clk` | 100 MHz clock |
| `rstn` | CPU reset button, active low |
| `rx_i` | UART RX into FPGA |
| `tx_o` | UART TX from FPGA |
| `miso_i` | ADXL362 SPI MISO |
| `mosi_o` | ADXL362 SPI MOSI |
| `sclk_o` | ADXL362 SPI SCLK |
| `cs_o` | ADXL362 chip select |
