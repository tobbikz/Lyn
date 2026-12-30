# Doctor: what Lyn sees of this computer (#989)

A program that works on one computer can fail on another. `lyn doctor` writes what Lyn sees here: version, system, kernel, processor, memory, limits, locale, tools and variables. Values of variables are never written, only a salted hash of each. `lyn doctor FILE` compares this computer with a record. `lyn doctor A B` compares two records. The differences that can matter come first: version, system, kernel, processor, memory, limits, locale, then tools, then variables.

```bash
lyn doctor
lyn doctor was
lyn doctor was other
```

`lyn doctor` printed, among the rest:

```
version lyn 1.10.0-wave5-kits
system Linux
kernel 6.18.68-1-cachyos-lts
machine x86_64
processor AMD Ryzen 9 7900X3D 12-Core Processor
features 68f8f628281ee1f357316bdaf0576a7d9cbf192e9408e9f089d7739e3a926731
memory 32010280 kB
limit nofile 1048576
limit stack 8388608
limit as unlimited
limit nproc 124931
locale 9685ad798ec9affd36ce57d305dfad4c99245e533deaed2a284b24e8a1ca62f6
tool gcc yes
```

A record of this computer compared with itself printed `same`. Two records that differ in the kernel and in `HOME` printed:

```
now kernel other-kernel
var HOME different
```

The value of `HOME` is not in the record and not in the comparison. `tests/cmd/doctor.lyn` writes a record, compares it, and looks that a variable value is not shown.
