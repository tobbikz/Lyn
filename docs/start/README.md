# Start

## Linux

1. Get `lyn-linux-x86_64` from the [last release](https://github.com/tobbikz/Lyn/releases/latest/download/lyn-linux-x86_64). The file is 11105231 bytes.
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

On Linux x86_64 with an empty `HOME`, `sha256sum` printed `56ba8a7f2636cd56c464b7f2db408b8277a47050db11883b1a2430b8ec732631`. `./lyn-linux-x86_64 --check` printed `made from its text, the same bytes: sha256 dd104ce7c9c21f0a6d7bb580a2cd4c9e2d9945c5bf6380fe27fa7a1e2fe68f04`. `./lyn-linux-x86_64` printed `installed` and the place, `.local/bin/lyn` of `HOME`. After that, `lyn --version` printed `lyn 0.4.1`, the number of [lyn.toml](../../lyn.toml). A first `hello.lyn` printed `hello from lyn`, and `lyn --check hello.lyn` printed `check ok`.

To update an install from a later `lyn-linux-x86_64` (the file `lyn seed` makes), check the bytes and run `lyn update`. A mismatch refuses and changes nothing:

```bash
lyn update lyn-linux-x86_64 SHA256 PREFIX
lyn uninstall PREFIX
```

`lyn uninstall` removes `PREFIX/lib/lyn` only when that folder is a Lyn, and removes `PREFIX/bin/lyn` only when it points into that install. A relative `bin/lyn` is resolved before the tree is removed. A symlink at `lib/lyn` is refused. Other files in the prefix stay. Tests use a temp prefix, never `~/.local`. Plain `http` is accepted only for loopback. A URL with userinfo is refused. Staging uses a fresh folder of mode 0700.

## Windows

There is no file to get for now. The one that was made for 0.4.1 is not signed, and an antivirus removed it.

From a copy of the repository, with a Lyn on the PATH, `lyn build --windows` makes `target/lyn.exe`, of 620544 bytes.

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
