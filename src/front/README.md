# Front

The front is `x86_64/fe.S`. It reads a `.lyn` file, parses it, and checks the types and the effects.

`lyn --check FILE` stops after this step. `lyn FILE` and `lyn --aot` go on to machine code in `src/host`.

A change of the front goes in `fe.S`.
