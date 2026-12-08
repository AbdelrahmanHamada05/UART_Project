# UART Transmitter and Receiver — Verilog RTL

This repository contains two separate UART RTL blocks:
- A synchronous UART transmitter with configurable parity.
- An oversampling UART receiver with start-bit, parity, and stop-bit checks.

The transmitter and receiver are independent modules. The repository does not contain a combined UART top-level module or a baud-rate generator.

## Repository structure

| Path | Description |
|---|---|
| UART_TX/RTL_Design/UART_TX.v | UART transmitter top module |
| UART_TX/RTL_Design/FSM_block.v | Transmitter control FSM |
| UART_TX/RTL_Design/serializer.v | LSB-first parallel-to-serial converter |
| UART_TX/RTL_Design/party_calc.v | Even/odd parity-bit calculation |
| UART_TX/TestBench/UART_TX_tb.v | Self-checking transmitter testbench |
| UART_TX/RTL_Design/run.do | QuestaSim / ModelSim transmitter script |
| UART_RX/RTL_Design/UART_RX.v | UART receiver top module |
| UART_RX/RTL_Design/FSM.v | Receiver control FSM |
| UART_RX/RTL_Design/data_samling.v | Input sampling and majority decision |
| UART_RX/RTL_Design/edge_bit_counter.v | Oversampling edge and bit counters |
| UART_RX/RTL_Design/deserializer.v | Serial-to-parallel converter |
| UART_RX/RTL_Design/start_check.v | Start-bit validation |
| UART_RX/RTL_Design/parity_check.v | Parity validation |
| UART_RX/RTL_Design/stop_check.v | Stop-bit validation |
| UART_RX/TestBench/UART_RX_tb.sv | Receiver testbench |
| UART_RX/RTL_Design/run.do | QuestaSim / ModelSim receiver script |

## UART frame format

Both blocks use the conventional asynchronous UART frame structure:
1. One low start bit.
2. Eight data bits, least-significant bit first.
3. An optional parity bit.
4. One high stop bit.

Parity configuration:
- PAR_EN = 0: no parity bit.
- PAR_EN = 1 and PAR_TYP = 0: even parity.
- PAR_EN = 1 and PAR_TYP = 1: odd parity.

## UART transmitter

### Interface

| Signal | Direction | Width | Description |
|---|---|---:|---|
| CLK | Input | 1 | Transmitter bit clock |
| RST | Input | 1 | Active-low asynchronous reset |
| PAR_EN | Input | 1 | Include a parity bit |
| PAR_TYP | Input | 1 | 0: even, 1: odd |
| DATA_VALID | Input | 1 | One-cycle request, accepted while BUSY is low |
| P_DATA | Input | 8 | Byte to transmit |
| TX_OUT | Output | 1 | Serial UART output |
| BUSY | Output | 1 | High while a frame is being transmitted |

The transmitter FSM sequences start, data, optional parity, and stop symbols. The serializer sends data bits LSB first. The parity calculator computes the selected parity bit when a request is accepted.

### Clock and request behavior

There is no baud-rate divider in the transmitter RTL. Each UART symbol lasts one CLK period, so CLK must be supplied at the desired UART bit rate.

DATA_VALID is accepted when BUSY is low. The byte and parity-enable setting are latched at acceptance, and the parity bit is calculated at that time. The caller may change P_DATA, PAR_EN, and PAR_TYP after the request has been accepted without changing the active frame. A request pulsed while BUSY is high is not accepted.

BUSY is asserted for the start, data, optional parity, and stop portions of a frame.

## UART receiver

### Interface

| Signal | Direction | Width | Description |
|---|---|---:|---|
| CLK | Input | 1 | Receiver oversampling clock |
| RST | Input | 1 | Active-low asynchronous reset |
| RX_IN | Input | 1 | Asynchronous serial input |
| prescale | Input | 6 | Number of CLK cycles per UART bit |
| PAR_EN | Input | 1 | Expect a parity bit |
| PAR_TYP | Input | 1 | 0: even, 1: odd |
| P_DATA | Output | 8 | Received byte |
| Parity_Error | Output | 1 | Parity comparison result |
| Stop_Error | Output | 1 | Stop-bit validation result |
| data_valid | Output | 1 | Successful-frame indication |

The receiver detects a low start level, checks it at the bit midpoint, samples the data bits, optionally checks parity, and checks that the stop bit is high. A successful frame produces data_valid at the end of the stop bit. Frames with a detected start glitch, parity error, or stop error are not marked valid.

The edge/bit counter uses prescale to time the UART bit periods. The data sampler uses a three-sample majority decision for the supported oversampling settings above four; the prescale=4 path uses a single midpoint sample. The current RTL is designed around prescale values 4, 8, 16, and 32. There is no runtime range check, so the integration logic must provide one of these values and keep it stable during a frame. PAR_EN and PAR_TYP must also remain stable for the duration of each received frame.

The start and stop checkers sample RX_IN directly at the calculated midpoint. The receiver's P_DATA output is in the CLK domain because sampling and deserialization are driven by CLK.

## Simulation

QuestaSim / ModelSim is the documented simulator flow. Run either script from the repository root:

**Transmitter**

    do UART_TX/RTL_Design/run.do

**Receiver**

    do UART_RX/RTL_Design/run.do

Each script resolves its own directory, compiles an explicit source list, launches its matching testbench, and loads the corresponding waveform setup.

The transmitter testbench checks five frames covering no parity and both parity types. It also changes the input data and parity controls immediately after acceptance to verify that the accepted frame is held internally.

The receiver testbench checks received data at prescale 4, 8, 16, and 32, including even parity, odd parity, no parity, and consecutive frames. It has bounded waits for data_valid and terminates with $fatal when an expected frame does not match.

## Reports and verification status

The repository includes historical SpyGlass lint reports and Synopsys Design Compiler reports for the transmitter. The transmitter synthesis reports are dated August 13, 2026, and the lint reports are from August 2026. They are archived results from an earlier RTL revision; they have not been regenerated after the current input-latching changes. The repository does not include a current receiver synthesis report.

The RTL, testbenches, and simulator scripts have been source-reviewed and updated. No compile, simulation, lint, synthesis, or hardware test was run as part of these updates. Therefore, the current revision should be treated as awaiting simulator verification rather than as a newly verified release.

## Current scope and limitations

- The transmitter uses CLK directly as its bit clock; it has no internal baud-rate generator.
- The receiver requires an external oversampling clock and a stable supported prescale setting.
- The receiver and transmitter are separate modules; there is no combined full-duplex UART wrapper.
- The receiver's parity status is updated when parity is checked. A frame configured without parity does not perform a new parity comparison.
- The design does not include FIFOs, flow control, configurable word length, or configurable stop-bit count.
- External integration logic is responsible for clock generation, reset sequencing, and any required clock-domain crossing.

## Concepts demonstrated

- UART start/data/parity/stop framing
- FSM-based protocol control
- Serial-to-parallel and parallel-to-serial conversion
- Oversampling and majority sampling
- Even and odd parity
- Error detection
- Synchronous handshaking and input latching
- Self-checking Verilog testbenches
- QuestaSim / ModelSim simulation flows