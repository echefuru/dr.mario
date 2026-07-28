# Dr. Mario in MIPS Assembly

A playable recreation of *Dr. Mario* written entirely in MIPS assembly for the University of Toronto's CSC258 course. The game renders directly to the MARS bitmap display and implements its gameplay, graphics, keyboard input, collision detection, and sound effects at the assembly level.

## Features

- Randomly generated two-colour capsules and viruses
- Capsule movement and rotation
- Collision and boundary detection
- Horizontal and vertical colour matching
- Block removal and cascading after matches
- Score-based increase in falling speed
- MIDI sound effects for rotation, landing, matching, and game over
- Pause, restart, and game-over states
- Custom pixel-art bottle, Dr. Mario, virus display, and game-over screen

## Requirements

- [MARS MIPS Simulator](https://dpetersanderson.github.io/)
- MARS **Bitmap Display**
- MARS **Keyboard and Display MMIO Simulator**

The game relies on MARS-specific syscalls for timing, random-number generation, sleeping, and MIDI output.

## Running the Game

1. Open `drmario.asm` in MARS.
2. Open **Tools → Bitmap Display** and use the following configuration:

   | Setting | Value |
   | --- | --- |
   | Unit Width in Pixels | `2` |
   | Unit Height in Pixels | `2` |
   | Display Width in Pixels | `64` |
   | Display Height in Pixels | `64` |
   | Base Address for Display | `0x10008000 ($gp)` |

3. Select **Connect to MIPS** in the Bitmap Display window.
4. Open **Tools → Keyboard and Display MMIO Simulator** and select **Connect to MIPS**.
5. Assemble and run the program.
6. Enter controls through the keyboard input area of the MMIO simulator.

## Controls

| Key | Action |
| --- | --- |
| `A` | Move capsule left |
| `D` | Move capsule right |
| `S` | Move capsule down |
| `W` | Rotate capsule |
| `P` | Pause or resume |
| `R` | Restart after game over |
| `Q` | Quit |

> Controls are read as lowercase keyboard input by the simulator.

## Implementation

The game is contained in a single MIPS assembly source file. It uses memory-mapped I/O for the bitmap display and keyboard, maintains gameplay state directly in memory, and draws each visual element using custom pixel and line routines. Capsule behaviour, matching, clearing, gravity, scoring, and state transitions are implemented without a game engine or external library.

## Authors

- Jiakun Chen
- John Ding

Developed as a CSC258 final project at the University of Toronto.

## Academic Integrity

This repository is shared as a portfolio project and for educational reference. If you are currently taking CSC258 or a similar course, do not copy or submit any part of this project as your own work.

## Disclaimer

*Dr. Mario* is a property of Nintendo. This is a non-commercial student recreation created for educational purposes and is not affiliated with or endorsed by Nintendo.

## License

No open-source license is provided. All rights are reserved by the project authors. Permission from both authors is required to copy, modify, or redistribute the code.
