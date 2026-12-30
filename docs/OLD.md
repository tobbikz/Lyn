# The value before the call

**This is a design. Lyn does not read `old` yet.** The owner has not approved it. No syntax was added. In `@post`, the result is already `ret` (`docs/SYNTAX.md`, `tests/language/ret_name.lyn`).

A later change of the syntax starts here (rule 9 of CONTRIBUTING.md). The owner says yes before there is code.

## What is missing

`@post{ret<=100}` names the value the function returns. There is no way to name the value a parameter had at entry. `@post{n>=old n}` is not a form today: `old` is an unbound name.

## What `n` means in `@post` today

`lyn try` ran these four pieces:

```text
[1] f/bump(n:I)>I@post{n==4}{n=n+1 ^n} ; print(str_int(bump(3)))
  4
[2] f/bump(n:I)>I@post{n==3}{n=n+1 ^n} ; print(str_int(bump(3)))
  FAIL 1: lyn: E503: postcondition failed in bump (in fn bump) at line 1
    called from main at line 2
  hint: A @pre or @post failed
[3] f/bump(n:I)>I@post{ret==n}{n=n+1 ^n} ; print(str_int(bump(3)))
  4
[4] f/keep(n:I)>I@post{n==3}{^n+1} ; print(str_int(keep(3)))
  4
```

After `n=n+1`, `n` in `@post` is **4**, the value at return. `@post{n==3}` fails. `@post{ret==n}` holds, so `n` and `ret` are the same 4. When the body does not assign `n`, `@post{n==3}` holds: the value at return is still the value that came in.

`old n` would be the value at entry. For `bump(3)` that is 3, even after `n=n+1`. `@post{ret==old n+1}` is the sentence about the value that came in. `@post{ret==n}` is the sentence about the value at return.

## The form

`old NAME` is the value of `NAME` at the start of the call. `NAME` is a parameter of that function, or a field of a parameter.

```
m/grow
f/grow(n:I)>I@post{ret>=old n}{^n+1}
f/main()>U/io{print(grow(3))}
```

If Lyn read `old`, that program would print `4`. It does not: `old` is unbound (`E311`).

## Lists, records, fields

- `old xs` is the list as it was. `len(old xs)` and `get(old xs,0)` read that copy. The body may `xs=push(xs,1)`; `old xs` does not follow.
- `old p` is the record as it was. `old p.x` is the field at entry. Fields cannot be assigned (`p.x=1` is not a form); a new record is made. `old p.x` still names the field of the value that came in.
- A list or a record inside a field is copied with it: `old p.xs` is the list that `p` had.
- `old` of a name that is not a parameter of this function is the same mistake as any other unbound name (`E311`).
- `old ret` is refused: `ret` is the value at return, and it had none at entry.

## Cost

Each `old NAME` in a `@post` keeps one copy of that value at entry, for the length of the call. A function whose `@post` does not say `old` keeps nothing extra. `--check` reads `old` as a name of the type of `NAME`. A run that does not check contracts does not pay for the copy.

## Alternatives

| Form | Why it was not chosen |
|---|---|
| `n'` or `n_in` | A second name for every parameter, even when `@post` does not need it |
| `entry n` | Longer, and `entry` is not a word the rest of the language uses |
| Save every parameter always | Pays on every call, including those with no `@post` |
| `old` only on numbers | Leaves lists, records and fields without a name for the value before the call |
| Use `n` in `@post` as the entry value | Today `n` is the value at return, as `lyn try` showed. Changing that would break `@post{ret==n}` |

`old NAME` is the form this page asks the owner to approve. Until that yes, Lyn does not read it.
