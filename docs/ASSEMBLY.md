# Assembly: what moves to Lyn and what stays

Every `.S` file of `src/front/x86_64` and `src/host/x86_64`, with where it goes (#863, #828). The rule is rule 2 of [CONTRIBUTING.md](../CONTRIBUTING.md). The owner left this choice to the inventory on 2026-12-30. `tests/dogfood/assembly_inventory.lyn` checks that each file has one row and that no row is left for a file that is gone.

| Goes to | Files | Lines |
|---|---:|---:|
| Lyn | 31 | 110115 |
| part | 7 | 16604 |
| assembly | 9 | 7892 |
| all | 47 | 134611 |

Lines were counted on `main` `b795c08`.

## How it was chosen

- **Lyn**: logic. Reading, checking, compiling, optimizing, formats, tools and built-ins that any program could write.
- **assembly**: what needs exact registers or the stack, the start of the process and the door to the system, memory that must not allocate, vector kernels, and ciphers whose time must not depend on a secret.
- **part**: both in one file. The row says which half goes where.

**Bound to** says what a port to another machine has to look at. `system` is a file that asks the operating system for files, processes, signals or memory, or holds such doors. `processor` is a file that only computes, so only its instructions change.

## What moves is removed

1. The piece in Lyn runs beside the old one only while the two are compared. A long step, as #1206, may keep both in the tree while the old one is still the default.
2. The change that makes the piece in Lyn the one that runs removes the old code from its `.S` file.
3. When nothing is left in the file, the file goes, with its line in `src/lyn.txt`, and its row moves to "Moved" below.
4. When half of a file moved, the row says what is left and the file is marked `assembly`.
5. The pull request says `Moved to Lyn:` and what moved, then `Removed:` and the file or the lines that went. `lyn rigor` asks for both.

A piece marked `Lyn` that is measured slower stays in assembly until it is not, and its row says the measure. Only the owner can accept a slower piece.

## Options and their cost

| Option | Cost |
|---|---|
| Keep everything in assembly | Each change of the language is written in assembly, and each new processor needs all of it again |
| Move everything, the collector and the ciphers too | Lyn would first need a part that never allocates, vector instructions and a promise of constant time |
| Move the logic and keep the small base, as here | One step at a time. The base that stays is 7892 lines in whole files, and the kernels of the files marked `part` |

## Order

1. #1204 `fmt.S`, the pilot. It measures how many lines of Lyn one of assembly becomes.
2. #1205 reading, parsing and checking.
3. #829 whether there is a middle form.
4. #1206 the code generator.
5. #1207 the optimizer.
6. #1208 tools, built-ins and the runtime. Tools and built-ins that stand alone may go earlier.

Before a step that needs them: #1201, #1149, #1202, #1203, #585.

## Moves to Lyn

| File | Lines | Bound to | Goes to | Step | What it is, and why |
|---|---:|---|---|---|---|
| `src/front/x86_64/fmt.S` | 687 | processor | Lyn | #1204 | The formatter. It works on text and stands alone |
| `src/front/x86_64/fe.S` | 12170 | processor | Lyn | #1205 | Reading, parsing and checking. Logic of the compiler |
| `src/front/x86_64/values.S` | 647 | processor | Lyn | #1204 | What a module remembers: `v/name:I=0`, and the place where it is kept while the program runs |
| `src/front/x86_64/fe_surface.S` | 12059 | processor | Lyn | #1205 | Records, enums, closures, types and effects. Logic of the compiler |
| `src/front/x86_64/marks.S` | 6461 | processor | Lyn | #1205 | The marks. All of it runs before the program |
| `src/front/x86_64/defer.S` | 955 | processor | Lyn | #1205 | `defer`: what it has, in each place where its block ends. It was made after the count of `b795c08` (#718) |
| `src/front/x86_64/names.S` | 1139 | processor | Lyn | #1205 | Whether each variable has a value |
| `src/front/x86_64/mistakes.S` | 395 | processor | Lyn | #1205 | Going on after a mistake. In Lyn the checker keeps a list of errors and needs no saved stack |
| `src/front/x86_64/syntax.S` | 827 | processor | Lyn | #1205 | The messages for a text that cannot be read |
| `src/front/x86_64/words.S` | 206 | processor | Lyn | #1205 | `and`, `or`, `not`, `break`, `continue` |
| `src/front/x86_64/prune.S` | 350 | processor | Lyn | #1205 | Taking unused functions out of a command |
| `src/front/x86_64/image.S` | 1734 | system | Lyn | #1205 | Saved images of commands and `--alone`. A file format |
| `src/host/x86_64/jit.S` | 12359 | processor | Lyn | #1206 | The code generator. Writing machine code is logic; `std/x86.lyn` already encodes it |
| `src/host/x86_64/opt.S` | 24962 | processor | Lyn | #1207 | The optimizer. It runs at compile time, and its output is compared program by program |
| `src/host/x86_64/recs.S` | 4251 | processor | Lyn | #1207 | Rewriting loops with records before they are compiled |
| `src/host/x86_64/guide.S` | 201 | processor | Lyn | #1208 | The cards of `lyn guide`. Text. It moves once the binary can carry a command without files |
| `src/host/x86_64/qa.S` | 2420 | system | Lyn | #1208 | `lyn qa`, a test runner like the other commands of `tools/cmd` |
| `src/host/x86_64/native.S` | 409 | system | Lyn | #1208 | Choosing the command from the arguments, and a few built-ins |
| `src/host/x86_64/box.S` | 425 | processor | part | #1208 | `Box`. Stays: the value is a cell of the collector, and compiled code calls these for each change, on the same memory that a variable has (`jit.S`, `words.S`) |
| `src/host/x86_64/bytes.S` | 973 | processor | part | #1208 | `Bytes`. To Lyn: `text_of`, and reading and writing files. Stays: the value, and what reads and changes one byte, that compiled code calls each time |
| `src/host/x86_64/agent.S` | 1400 | processor | Lyn | #1208 | Handshake and provenance: records and text |
| `src/host/x86_64/tui.S` | 418 | system | Lyn | #1208 | The old `tui_*` built-ins that write text |
| `src/host/x86_64/quantum.S` | 1139 | processor | Lyn | #1208 | A simulator of at most 3 qubits: 8 amplitudes |
| `src/host/x86_64/spine.S` | 10742 | processor | Lyn | #1208 | The many built-ins off the hot path, such as clocks, scars and skills |
| `src/host/x86_64/kits.S` | 2844 | system | Lyn | #1208 | Doors to SQL, the network and other programs |
| `src/host/x86_64/json.S` | 1105 | processor | Lyn | #1208 | `json_parse`, `json_stringify`, `map_or` |
| `src/host/x86_64/text.S` | 1645 | system | Lyn | #1208 | Text, arguments, folders and processes |
| `src/host/x86_64/png.S` | 830 | processor | Lyn | #1208 | Reading PNG files |
| `src/host/x86_64/unpack.S` | 3721 | processor | Lyn | #1208 | gzip, bzip2, zstd, xz. Needs bit operations (#1202) and bytes (#585) |
| `src/host/x86_64/sort.S` | 1527 | system | Lyn | #1208 | Sorting lines and walking folders |
| `src/host/x86_64/mathf.S` | 1645 | processor | Lyn | #1208 | Mathematics on Float, within its documented error. `sqrt` and `fma` become instructions of the compiler |
| `src/host/x86_64/core/digits.S` | 746 | processor | Lyn | #1208 | Decimals to text and back |
| `src/host/x86_64/core/time.S` | 1066 | system | Lyn | #1208 | Dates and time zones |
| `src/host/x86_64/core/out.S` | 1449 | system | Lyn | #1208 | Buffered files and `printf` |
| `src/host/x86_64/core/more.S` | 1025 | system | Lyn | #1208 | Folders, `realpath`, `strerror`, `qsort`, the table of `ffi_sym` |

## Moves in part

| File | Lines | Bound to | Goes to | Step | What it is, and why |
|---|---:|---|---|---|---|
| `src/host/x86_64/debug.S` | 1853 | system | part | #1208 | To Lyn: the commands of `lyn debug` and the reports. Stays: reading the stack and the positions that the generated code keeps |
| `src/host/x86_64/prof.S` | 1141 | system | part | #1208 | To Lyn: the reports of `lyn prof`. `lyn stat` is `tools/cmd/stat.lyn`. Stays: the sampling signal, the counters in the generated code, and the network count of a run that `lyn stat` asked for |
| `src/host/x86_64/grep.S` | 1160 | system | part | #1208 | To Lyn: options, context and output. Stays: the vector search for a text |
| `src/host/x86_64/scan.S` | 1008 | system | part | #1208 | To Lyn: `io_lines`, `io_last`, `io_number`, `io_uniq`. Stays: counting bytes and lines with vectors |
| `src/host/x86_64/raster.S` | 2265 | processor | part | #1208 | To Lyn: shapes, layout of text, clipping. Stays: filling and blending pixels |
| `src/host/x86_64/words.S` | 1560 | processor | part | #1208 | To Lyn: what builds and grows maps. Stays: the length and the slices of texts that every program runs |
| `src/host/x86_64/core/win.S` | 7671 | system | part | #1208 | To Lyn: paths, environment and the translation of each call. Stays: the door `win_sys` and the calls into the system |

## Stays in assembly

| File | Lines | Bound to | Goes to | Step | What it is, and why |
|---|---:|---|---|---|---|
| `src/host/x86_64/core/sys.S` | 807 | system | assembly | none | The start of the process, `syscall`, signals |
| `src/host/x86_64/core/win_alone.S` | 19 | system | assembly | none | The data that `win.S` needs beside a program in assembly |
| `src/host/x86_64/core/mem.S` | 775 | processor | assembly | none | Copying and comparing bytes with vectors, reading aligned pieces of a page |
| `src/host/x86_64/core/heap.S` | 513 | system | assembly | none | `malloc` over `brk`, and over one far piece when that has no more room. It must not allocate |
| `src/host/x86_64/stack.S` | 839 | processor | assembly | none | It changes the stack of who runs, and reads the registers. Who runs is decided in Lyn, `std/task.lyn` |
| `src/host/x86_64/gc.S` | 1376 | system | assembly | none | The collector reads registers and the stack, and must not allocate |
| `src/host/x86_64/ffi.S` | 654 | processor | assembly | none | Calls by address, with exact registers and stack |
| `src/host/x86_64/fsum.S` | 998 | processor | assembly | none | Vector sums of Floats with a calling convention of its own |
| `src/host/x86_64/crypt.S` | 2080 | processor | assembly | none | Ciphers and hashes that take the same time whatever the secret |
| `src/host/x86_64/pq.S` | 1122 | processor | assembly | none | The same for post-quantum keys |

## Moved

Nothing yet. Each row here names the `.S` file that left and the `.lyn` file that took its place.
