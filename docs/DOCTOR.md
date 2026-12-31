# Doctor: what Lyn sees of this computer (#989)

A program that works on one computer can fail on another. `lyn doctor` writes what Lyn sees here: version, system, kernel, processor, memory, limits, locale, tools and variables. Values of variables are never written, only a salted hash of each. `lyn doctor FILE` compares this computer with a record. `lyn doctor A B` compares two records. The differences that can matter come first: version, system, kernel, processor, memory, limits, locale, then tools, then variables.

```bash
lyn doctor
lyn doctor was
lyn doctor was other
```

`lyn doctor` printed, among the rest:

```
version lyn 0.4.0
system Linux
kernel 6.18.44-fc-v5796
machine x86_64
processor Intel(R) Xeon(R) Processor @ 2.30GHz
features 048b8f78333b45d666f79c2d7c58a60fe1bb047704ba0ae93bf52084cd3d35d8
memory 8216156 kB
limit nofile 20000
limit stack 8388608
limit as unlimited
limit nproc 32012
locale bae04d01fa1aa07fd6e418fc06cefd64064de881569e6ddd333803a0b606cd8b
tool gcc yes
```

A record of this computer compared with itself printed `same`. Two records that differ in the kernel and in `HOME` printed:

```
now kernel other-kernel
var HOME different
```

The value of `HOME` is not in the record and not in the comparison. `tests/cmd/doctor.lyn` writes a record, compares it, and looks that a variable value is not shown.
