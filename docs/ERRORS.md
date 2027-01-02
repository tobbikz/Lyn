# Errors

Each `Exxx` that a program can print. `lyn explain CODE` prints the cause, a bad example and a good one. `lyn explain --list` names every code. The longer notes are in [QA_DEBUG.md](QA_DEBUG.md), [MARKS.md](MARKS.md), [SYNTAX.md](SYNTAX.md) and [limits](limits/README.md).

| Code | What it means |
|---|---|
| `E300` | a function that does not exist, or a module that has no such member |
| `E301` | an `xc` change that does not say `/xc` (`xc mutator needs / xc`) |
| `E303` | a wrong number of arguments |
| `E304` | `break` or `continue` outside of a loop |
| `E305` | a field or a method that the value does not have |
| `E306` | a record made without one of its fields |
| `E307` | a field given twice |
| `E308` | a type or a record that nobody declares, or that this module does not import |
| `E309` | a field that gets a value of another type |
| `E310` | an argument or a result of another type than the function says |
| `E311` | an effect that the function does not declare, or a name that nothing gives a value to |
| `E312` | a function that says a number, and gives `None` |
| `E313` | a function that says it gives a value, and has a way that ends without it |
| `E314` | a function that is not `.f/`, used from another module |
| `E315` | two functions, types, parameters or fields with the same name, or a name that is already what the module remembers (`v/`) |
| `E317` | a written number that no `F` is, because an `F` has 53 bits |
| `E318` | an `I` where an `F` is declared |
| `E319` | a function of the language that gets something it does not take |
| `E320` | `+`, `-`, `*` or `/` of what is no number |
| `E321` | a condition that is not a `B`, or a comparison the two types do not allow. 0, `""` and an empty list are not false: the error says how to ask it, as in `n==0`, `s!=""` or `len(xs)==0` |
| `E322` | an effect that there is not |
| `E323` | a written number that does not fit in an `I` |
| `E324` | a value with more than 20,000 things one inside of the other |
| `E325` | a variable that gets another type than the one it was made with |
| `E326` | two modules of the program with the same name |
| `E327` | a match that has no case for something that can come |
| `E328` | a case that the type does not have |
| `E329` | `?` or `or_else` of what is no `Option` and no `Result`, or a `?` that nobody can take |
| `E330` | a name that is kept for something that is not made yet |
| `E331` | a program that was asked to be Lyn, and is not |
| `E332` | a `Result` that a line gives and nobody looks at |
| `E333` | `json_stringify` of a `Result` |
| `E334` | `or_else` whose two values are not of one type |
| `E335` | `json_read` without the name of a type, or with one that JSON cannot say ([JSON.md](JSON.md)) |
| `E336` | a `defer` with a way out in it, or a `?` that comes after one and is not worked out once ([DEFER.md](DEFER.md)) |
| `E340` | a text from outside gets to a path, a question of SQL, a command, the name of a program, or HTML, without a verifier |
| `E341` | a value that was verified, but for another use |
| `E342` | a function that says it verifies, and looks at nothing |
| `E343` | a use that there is not, or a `V` that says none |
| `E503` | a `@pre` or a `@post` that failed |
| `E504` | `fuel exhausted`, a `run_task` whose budget is over, more steps than `LYN_STEPS` ([Guest](GUEST.md)), or `@fuel` counted more than 4095 calls deep |
| `E505` | quota exhausted |
| `E506` | the recursion limit: that of `recursion_limit(n)`, or the stack is full ([Limits](limits/README.md)) |
| `E507` | environment stack exhausted: too many live locals, or recursion |
| `E508` | out of memory |
| `E509` | entropy exhausted |
| `E513` | an integer overflow, or `to_int` of an `F` that is NaN or outside the `I` range |
| `E514` | division by zero. When the divisor is written and is 0, `--check` says it too |
| `E515` | `get` or `list_set` (`xs[9]` and `xs[9] = 5` in the easy form) outside of a list, `map_at` (`m["a"]` in the easy form) of a key that the map does not have, or `tensor_get` outside of a `Ten`. When the list and the index are both written, `--check` says it too, and names the index and the length |
| `E516` | Lyn loads no libraries of others |
| `E517` | a value of the right type that cannot be |
| `E518` | a function with more than 2000 variables, or no room for its code |
| `E519` | a program that was started did not start, or ended badly; or `stack_go` and the others of [Tasks](TASKS.md) got a stack that is not there |
| `E540` | prose or markdown is not wire, or the line is not a `lyn_intent` envelope |
| `E541` | no other languages or browsers inside Lyn |
| `E542` | `need-kind`, or `need-kind-or-fields` |
| `E545` | quantum cap exceeded, max 3 qubits |
| `E546` | invalid qubit id, or a `cnot` that is not of two distinct qubits |
| `E547` | quantum `break_measure` active |
| `E560` | secret must not flow to public |
| `E561` | macro proof required |
| `E570` | `--safe-check`: double-assign |
| `E571` | `--safe-check`: use-after-move |
| `E572` | `--safe-check`: loan alias, or transfer while loaned |
