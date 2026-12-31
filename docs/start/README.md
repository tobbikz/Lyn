# Start

## Linux

1. Get `lyn-linux-x86_64` from the [last release](https://github.com/tobbikz/Lyn/releases/latest/download/lyn-linux-x86_64). The file is 6314307 bytes.
2. Check it, then install it:

```bash
curl -fsSL -o lyn-linux-x86_64 https://github.com/tobbikz/Lyn/releases/latest/download/lyn-linux-x86_64
sha256sum lyn-linux-x86_64
chmod +x lyn-linux-x86_64
./lyn-linux-x86_64 --check
./lyn-linux-x86_64
export PATH="$HOME/.local/bin:$PATH"
lyn --version
```

On a clean Linux x86_64 with an empty `HOME`, `curl` wrote a file of 6314307 bytes. `sha256sum` printed `940e2844b6640f7bbbc9b03b1e614ae72804e0d8abda6418bd4017d78d5db606`. `./lyn-linux-x86_64 --check` printed `made from its text, the same bytes: sha256 d70161325d1088da2153f294ae0103b54d6832c7b95d3ae4f30465484000bc35`. `./lyn-linux-x86_64` printed `installed /home/clean/.local/bin/lyn`. After that, `lyn --version` printed `lyn 1.10.0-wave5-kits`, the number of that release; the next ones say the one of [lyn.toml](../../lyn.toml). A first `hello.lyn` printed `hello from lyn`, and `lyn --check hello.lyn` printed `check ok`.

To update an install from a later `lyn-linux-x86_64` (the file `lyn seed` makes), check the bytes and run `lyn update`. A mismatch refuses and changes nothing:

```bash
lyn update lyn-linux-x86_64 SHA256 PREFIX
lyn uninstall PREFIX
```

`lyn uninstall` removes `PREFIX/lib/lyn` only when that folder is a Lyn, and removes `PREFIX/bin/lyn` only when it points into that install. A relative `bin/lyn` is resolved before the tree is removed. A symlink at `lib/lyn` is refused. Other files in the prefix stay. Tests use a temp prefix, never `~/.local`. Plain `http` is accepted only for loopback. A URL with userinfo is refused. Staging uses a fresh folder of mode 0700.

## Windows

The last release has no Windows file. From a copy of the repository, with a Lyn on the PATH:

```bash
lyn build --windows
```

It printed `built target/lyn.exe`. That file is 589312 bytes.

## macOS

Planned. There is nothing to install yet.

## A first project

```bash
git clone https://github.com/tobbikz/Lyn.git && cd Lyn
lyn build
target/debug/lyn new hello
cd hello
../target/debug/lyn main.lyn
../target/debug/lyn --check main.lyn
```

`lyn new hello` wrote `README.md`, `main.lyn`, `src/greet.lyn`, `tests/greet.lyn`, and `tools/hello.lyn`. The run printed `hello, world`. The check printed `check ok`.

`lyn try` shows the language on one card, and `lyn try '1+1'` runs a piece without a file. See [TRY.md](../TRY.md).
