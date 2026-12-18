# Bidirectional Room Visitor Counter

A room occupancy counter for the **8051** microcontroller. Two IR sensors at the doorway tell the difference between someone **entering** and someone **leaving**, and a 16x2 LCD shows how many people are inside. The firmware is written in 8051 assembly.

```
Room Visitors
Inside: 03
```

## How it works

The sensors are placed one behind the other in the doorway. **Sensor A** is outside and **Sensor B** is inside. The order in which they are blocked gives the direction:

| Sequence                | Meaning | Count  |
| ----------------------- | ------- | ------ |
| A is blocked, then B    | Entering | +1    |
| B is blocked, then A    | Leaving  | -1    |
| One sensor only, then released | Ignored | unchanged |

After a count, the program waits until **both** sensors are clear again, so one person is never counted twice.

```mermaid
flowchart TD
    S([Start]) --> I[Initialize ports and LCD<br/>count = 0]
    I --> P{Poll sensors}
    P -- A blocked --> A{B blocked next?}
    A -- yes --> E[Entry: count + 1<br/>stops at 99]
    A -- A released first --> P
    P -- B blocked --> B{A blocked next?}
    B -- yes --> X[Exit: count - 1<br/>stops at 0]
    B -- B released first --> P
    E --> D[Update LCD]
    X --> D
    D --> W[Wait until both sensors are clear]
    W --> P
```

## Hardware

![Block diagram of the connections](assets/wiring.svg)

| Signal             | 8051 pin | Notes                         |
| ------------------ | -------- | ----------------------------- |
| IR sensor A (outside) | P2.0  | active low (LOW = blocked)    |
| IR sensor B (inside)  | P2.1  | active low (LOW = blocked)    |
| LCD RS             | P3.0     |                               |
| LCD E              | P3.1     |                               |
| LCD D4 to D7       | P3.4 to P3.7 | 4-bit mode                |
| Crystal            | XTAL1 / XTAL2 | 11.0592 MHz              |

The code only writes to the LCD, so the LCD's RW pin goes to ground.

**Parts used**
- AT89S52 microcontroller (with a 40-pin socket)
- 2 x IR obstacle sensors
- 16x2 character LCD (HD44780 compatible)
- 11.0592 MHz crystal, capacitors and resistors
- USBasp programmer
- Breadboard and jumper wires

## Firmware

| Item            | Detail                                                    |
| --------------- | --------------------------------------------------------- |
| Source          | [`main.asm`](main.asm)                                    |
| Ready to flash  | [`counter.hex`](counter.hex)                              |
| Counter         | register `R7`, range 0 to 99, shown as two digits         |
| LCD             | 4-bit mode with hand-written init, command and data routines |
| Delays          | `DELAY_MS` loop calibrated for 11.0592 MHz                 |

### Build in Keil µVision

1. Create a project and choose the **Atmel AT89S52**.
2. Add `main.asm`.
3. In **Options for Target**, set the crystal to **11.0592 MHz** and tick **Create HEX file**.
4. Build. The output is `counter.hex`.

### Flash with USBasp

1. Open **ProgISP** and select **AT89S52**.
2. Load `counter.hex`.
3. Connect the USBasp to the ISP pins (RST, P1.5, P1.6, P1.7) and program the chip.

### Simulate

The firmware can be tested without hardware in **EdSim51**. The simulator's LCD is wired to a different port than the breadboard build, so the LCD routines in the simulator version use port 1. This repository holds the port 3 version for the real circuit.

## Limitations

- The sensors are polled and not debounced, so a very fast or very slow crossing can be missed.
- The count is kept in a register and is lost when power is removed.
- The counter stops at 99 and never goes below 0.

## Status

The firmware builds with no errors in Keil and works in simulation. The breadboard build is in progress.

## Project structure

```
visitor-counter-8051/
├── main.asm          # firmware source
├── counter.hex       # compiled output
├── assets/wiring.svg # connection diagram
└── README.md
```
