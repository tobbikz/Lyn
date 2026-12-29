# Contracts between teams (#969)

Who gives data publishes its form: a contract. Who uses the data is checked against it before a change is deployed, and the data are checked
again when a program reads them.

## A contract

One column on each line: `NAME TYPE [LOW..HIGH] [required]`. `TYPE` is `I`, `F`, `S` or `B`; `LOW..HIGH` limits a whole number; `#` begins a note.
A contract needs at least one column and no column twice; `LOW..HIGH` is only for `I` and takes two whole numbers, the lower one not over the higher one; a column has at most one range and one `required`.

```
# people, from team A
id I required
name S required
age I 0..150
note S
```

## Before a change: `lyn contract OLD NEW PROGRAM...`

It compares two versions of the contract with the programs (files, or folders with all the `.lyn` below). A program uses a column when it writes its
name as a text, `"age"`, as `contract.cell` asks.

`old.contract` to `typed.contract` (`age` changes type; `note` is removed):

```
changed age from I 0..150 to S: used by apps/pay.lyn
removed note (S): nobody uses it
contract: 1 columns that are used were removed or changed
```

`old.contract` to `gone.contract` (`name` is used):

```
removed name (S required): used by apps/mail.lyn, apps/pay.lyn
contract: 1 columns that are used were removed or changed
```

`old.contract` to `add.contract` (`email` is added):

```
added email: nobody breaks
contract: ok for 2 programs
```

A column that is used and removed, or whose type or rule changed, makes it end with 1 and names each program that uses it. A column that nobody
uses may go; a new column breaks nobody, and data with columns that the contract does not have follow it. A name that appears only in a `//` note is not a use.

## At run time: `std/contract.lyn`

```lyn
i/contract
f/main()>U/io,fs,ffi{
  rows:=contract.rows("people.contract","people.csv")
  print(contract.cell(get(rows,0),get(rows,1),"age"))
}
```

`contract.rows` reads the data (`std/csv.lyn`) and gives the rows only when every row follows the contract. When one does not, the program stops
before it uses any, with the file and the line of each one (a cell with line ends inside counts its lines):

```
lyn: contract: people.csv:3: name is "": it is required
lyn: contract: people.csv:3: age is "abc": not I
lyn: contract: people.csv:4: age is "200": above 150
lyn: 3 of the data break people.contract
```

`lyn contract --data CONTRACT DATA...` says the same problems without a program:

```
people.csv:3: name is "": it is required
people.csv:3: age is "abc": not I
people.csv:4: age is "200": above 150
contract: 3 of the data break it
```

`contract.problems(contract, data, where)` gives the list, for a program that wants to decide itself.

## What it does not do

- It finds a use by the name written as a text. A program that makes the name of a column at run time is not seen as a user.
- Only data of comma separated values. Typed JSON is #719, typed rows #881, rules of quality #884.
