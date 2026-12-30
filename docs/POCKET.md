# Lyn in a pocket: a study (#974)

How small a Lyn program is today, and what is missing for a small device. No port: only the measure and the plan.
`lyn pocket [FILE]` measures again on the computer where it runs; without FILE, the smallest program that prints (`f/main()>U/io{print(1)}`).

## The smallest program today

Measured on 2026-12-28, Linux x86-64, `lyn 1.10.0-wave5-kits`:

| What | Value | How |
|---|---|---|
| file | 610528 bytes | `lyn --aot`, then the size of the file: one static binary, no libc, no other file |
| memory | 6.5 MB at its peak (6656 KB) | `lyn stat`, the `file` row: the binary itself, median of 5 |

Nearly all of the file is the runtime, which goes whole into every program (#639). The peak is the runtime that starts, not the program (#635).

## Two devices

| | Raspberry Pi Zero 2 W | Raspberry Pi Pico |
|---|---|---|
| processor | Broadcom RP3A0: 4 Arm Cortex-A53, 64-bit Armv8-A, 1 GHz | RP2040: 2 Arm Cortex-M0+, 32-bit Armv6-M (Thumb only), 133 MHz |
| memory | 512 MB | 264 KB |
| storage | SD card | 2 MB flash |
| system | Linux arm64 | none: no Linux, no memory unit |
| does today's program fit | yes: 6.5 MB of 512 MB | no: 6.5 MB is about 25 times 264 KB; the file (610528 bytes) fits in the flash |
| what Lyn needs | an arm64 code generator for the JIT and `--aot`; the Linux arm64 system calls in `std/sys.lyn`; the runtime of `src/host`, that today is only `x86_64` (85615 lines on 2026-12-28). #728 is that plan | a Thumb code generator; a runtime with no system: no `mmap`, `fork`, files, or memory that becomes code (the JIT); and a peak far below 264 KB, which means a different, much smaller runtime |

The numbers of the devices are those of their makers. No device was run: there is none here, and Lyn does not make arm code yet.

## The answer

- **Raspberry Pi Zero 2 W: later.** The program already fits in its memory and storage; what is missing is the processor. When #728 brings Linux arm64, it is a port and not a new design.
- **Raspberry Pi Pico: no.** Not with this runtime: the peak alone is many times its memory, and every piece of the runtime expects Linux. It would be another, small runtime, and that is not a port.

## What this does not say

- How fast a program goes on either device: none was run.
- Whether a smaller runtime is possible: #639 and #635 measure the size and the peak of the base.
