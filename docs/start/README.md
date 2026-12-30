# Start

## Linux

Get `lyn-linux-x86_64` from the [last release](https://github.com/tobbikz/Lyn/releases/tag/v1.0.0). That file is 6314307 bytes. Its SHA-256 is `940e2844b6640f7bbbc9b03b1e614ae72804e0d8abda6418bd4017d78d5db606`.

```bash
sha256sum lyn-linux-x86_64
chmod +x lyn-linux-x86_64
./lyn-linux-x86_64
export PATH="$HOME/.local/bin:$PATH"
lyn --version
```

`sha256sum lyn-linux-x86_64` printed `940e2844b6640f7bbbc9b03b1e614ae72804e0d8abda6418bd4017d78d5db606`. `./lyn-linux-x86_64` installs Lyn in `~/.local`. `./lyn-linux-x86_64 --check` only makes it and looks; it printed `made from its text, the same bytes`. `lyn --version` printed `lyn 1.10.0-wave5-kits`.

## Windows

The last release has no Windows file. With a Lyn on the PATH, from a clone:

```bash
lyn build --windows
```

It printed `built target/lyn.exe`. That file is 589312 bytes. On Windows, `lyn build` writes that file. A run of `lyn build` on Windows itself was not repeated here.

## macOS

Planned. There is nothing to install yet.

## A first project

`lyn build` needs a Lyn already on the PATH.

```bash
git clone https://github.com/tobbikz/Lyn.git && cd Lyn
lyn build
target/debug/lyn new hello
cd hello
../target/debug/lyn main.lyn
../target/debug/lyn --check main.lyn
```

`lyn new hello` wrote `README.md`, `main.lyn`, `src/greet.lyn`, `tests/greet.lyn`, and `tools/hello.lyn`. The run printed `hello, world`. The check printed `check ok`.
