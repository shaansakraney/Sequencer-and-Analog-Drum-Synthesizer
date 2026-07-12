# Sequencer and Analog Drum Synthesizer

![Nexys A7 driving the breadboarded kick/snare synth](media/Hardware.jpeg)

An FPGA-based two-layer, 8-step drum sequencer, built on a custom processor and targeting a
Digilent Nexys A7-100T. Patterns are programmed with the board's switches and buttons, mirrored
on VGA and the 7-segment/LED displays, and each layer's trigger is sent out over a Pmod header
to fire one of two breadboarded analog drum-synth circuits (kick and snare), which are summed by
a passive mixer and sent to an amp.

All of the sequencing logic runs as hand-written assembly on a custom single-cycle processor
(built in an earlier course lab), rather than as dedicated control HDL — the "brain" of the
sequencer is a program (`drumsequencer.s`), not a state machine.

## Architecture

- **Processor** (`lab10finalProj.srcs/sources_1/imports/proc/`) — a custom single-cycle
  processor (`processor.v`) with an ALU, register file, multiply/divide unit, and RAM/ROM, built
  in an earlier course lab and reused here as the sequencer's compute core.
- **`Wrapper.v`** — the top-level module. It instantiates the processor, register file,
  instruction/data memories, two clocking-wizard PLLs (`clk_wiz_0`, `clk_wiz_1`) for the 50 MHz
  processor clock and VGA pixel clock, a VGA controller, and wires FPGA switches/buttons/LEDs/
  7-segment display to processor registers.
- **Registers as memory-mapped I/O** — switches and buttons are read into specific registers;
  specific output registers drive the LEDs and the `layer0`/`layer1` Pmod (JA) trigger lines that
  fire the external analog drum synth circuits.

## Analog drum synth circuits

Each layer's Pmod trigger line feeds a separate op-amp ringing circuit on the breadboard, tuned
to sound like a kick or a snare when hit with a digital pulse; the two are then summed by a
passive mixer before going to an amp.

| Kick | Snare |
|---|---|
| ![Kick drum circuit](media/Kick%20Circuit%20Diagram.png) | ![Snare drum circuit](media/Snare%20Circuit%20Diagram.png) |

![Audio output / mixer circuit](media/MixerCkt.jpeg)

The mixer AC-couples both drum outputs, sums them through matched 10 kΩ resistors into a single
node, and buffers that through a final 10 kΩ to the audio output.

## Controls

Per the register map documented in `drumsequencer.s`:

| Control | Function |
|---|---|
| `SW[15:8]` | 8 step on/off switches for the currently selected layer |
| `SW[0]` | Play / stop |
| `BTNU` / `BTND` | Move up / down between the two pattern layers |
| `BTNC` | Save the current switch pattern into the selected layer |
| LEDs | Mirror the saved step pattern for the active layer |
| RGB LED | Green while playing, red while stopped |
| 7-segment display | Shows which layer (1 or 2) is currently selected |
| VGA output | Renders the two 8-step patterns as bar rows, with the current playhead step highlighted |
| Pmod JA[1:2] (`layer0`, `layer1`) | Trigger outputs to the kick/snare analog synth circuits |

![VGA output showing the kick and snare step patterns, with the current step highlighted](media/Display.jpeg)

## Repo layout

- `lab10finalProj.srcs/` — HDL sources: the processor, ALU, register file, multiply/divide unit,
  and memories (imported from earlier labs), plus the two `clk_wiz` clocking IP cores
- `master.xdc` — Nexys A7-100T pin constraints
- `drumsequencer.s` — assembly source implementing all sequencer logic
- `colors.mem`, `image.mem` — VGA framebuffer/palette memory initialization files
- `lab10finalProj.xpr` — Vivado project file
- `media/` — hardware/display photos and analog circuit diagrams

Vivado's generated build directories (`.cache`, `.gen`, `.hw`, `.ip_user_files`, `.runs`, `.sim`)
are not tracked — they're fully reproducible from the `.xpr` and sources above.

## Known gaps

`Wrapper.v` instantiates a `VGAController` module (`myVga`) with the port list:

```
VGAController myVga(.clk(clock), .reset(1'b0), .hSync(hSync), .vSync(vSync),
    .VGA_R(VGA_R), .VGA_G(VGA_G), .VGA_B(VGA_B),
    .L1data(L1Data), .L2data(L2Data), .Timedata(Leds32[15:8]),
    .currLayer(currLayer), .isPlay(play));
```

`VGAController.v` and `VGATimingGenerator.v` were provided as part of a course VGA lab kit and
were never part of this repo — they lived outside the project directory and aren't included here.
To build the project you'll need to supply your own implementation matching the interface above.

`drumsequencer.s` also needs to be assembled into `drumsequencer.mem` (12-bit instruction
address, 32-bit words) with the course's processor assembler before synthesis or simulation —
that toolchain isn't part of this repo either.

## Building

1. Open `lab10finalProj.xpr` in Vivado (2021.1 or compatible).
2. Add `VGAController.v` / `VGATimingGenerator.v` to `sources_1` (see Known gaps above).
3. Assemble `drumsequencer.s` into `drumsequencer.mem` and make sure it's on the project's
   instruction-memory search path (`Wrapper.v`'s `INSTR_FILE` parameter points `ROM` at it).
4. Generate a bitstream and program a Nexys A7-100T.
