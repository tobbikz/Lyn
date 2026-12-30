# Start

`lyn build` needs a Lyn already on the PATH. On GitHub, the block below has a copy button.

```bash
git clone https://github.com/tobbikz/Lyn.git && cd Lyn
lyn build
target/debug/lyn new hello
cd hello
../target/debug/lyn main.lyn
../target/debug/lyn --check main.lyn
```

`lyn new hello` wrote `README.md`, `main.lyn`, `src/greet.lyn`, `tests/greet.lyn`, and `tools/hello.lyn`. The run printed `hello, world`. The check printed `check ok`.

## Install (easy)

Linux and Windows x86_64 (see below). Lyn builds itself: its own assembler and linker (`std/x86.lyn`), its own C library. No `cc`, `as`, `ld` or libc.

On a computer without a Lyn, get `lyn-linux-x86_64` from the [last release](https://github.com/tobbikz/Lyn/releases) and run it. It needs no
other program, not even a shell.

The current release is `v1.0.0`. Its file `lyn-linux-x86_64` is 6314307 bytes. The release page does not print a hash. The SHA-256 of that downloaded file is `940e2844b6640f7bbbc9b03b1e614ae72804e0d8abda6418bd4017d78d5db606`. Check it with:

```bash
sha256sum lyn-linux-x86_64
```

```bash
chmod +x lyn-linux-x86_64
./lyn-linux-x86_64               # makes Lyn from its text, looks that it is the same byte by byte, installs it in ~/.local
export PATH="$HOME/.local/bin:$PATH"
lyn --version
```

That one file is a program in Lyn with Lyn and its text inside (`tools/first.lyn`). `--check` only makes it and looks; a PREFIX installs it
somewhere else. When what the text makes is not what the file brings, it says so and installs nothing.

To work on Lyn, with a Lyn installed:

```bash
git clone https://github.com/tobbikz/Lyn.git && cd Lyn
lyn build                        # target/debug/lyn, in half a second
target/debug/lyn install         # ~/.local/lib/lyn and ~/.local/bin/lyn
target/debug/lyn seed            # target/lyn-linux-x86_64: the file of a release
```

`lyn install /opt/lyn` puts it somewhere else. macOS waits for the runtime port: there is nothing to install there yet.

**Windows.** `lyn build --windows` makes `target/lyn.exe`, one file of 470 KB that needs nothing; there `lyn build` makes itself. The sentence that the bytes are the same as from Linux was not checked again here: this change did not compare a Linux build and a Windows build of one commit, byte by byte. The only run the page cites is Wine on 2026-12-23, 163 of 164, and that run counted tests. It
runs programs, `lyn qa`, the commands, `--aot` (a `.exe` of its own), other programs, the network and TLS with the certificates that Windows trusts, windows on the screen
(`std/w32.lyn`), terminals (`proc.start_terminal`), a `fork` that lives beside who made it, `lyn seed`, `lyn install` and `lyn as`. `lyn as --windows` on this Linux binary wrote a file and exited 0. A run of `lyn as` on Windows itself was not repeated here. `sh` is `lyn sh`: nothing else has to be
there. What it asks of the system is in one file, `src/host/x86_64/core/win.S`, by the DLLs that every Windows has. `C:\Users\me` is `/c/Users/me` too.
Tried with Wine on 2026-12-23: 163 of the 164 runs that `lyn qa` had then pass; the other one needs links to folders, that Wine does not make, and passes on Windows. Not there yet: images of the commands (each one
is read when it starts, some 12 ms), and sessions of TLS that are kept from one process to another.
