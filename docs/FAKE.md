# A world for a test (#699)

Code that reads files, asks the time or uses the network is tested without them: `std/fake.lyn` runs it in a world that the test makes. The code stays as it is.

`examples/fake.lyn`:

```easy
module fake_example

// A test without the disk, the clock or the network: the same code runs in a world that the test makes.
import fake

fn report() {
    t = read_file("sales.txt")
    write_file("out.txt", "{now_ms()}: {t}")
    sleep_ms(60000)
    write_file("price.txt", http_get("http://shop.com/price"))
}

fn main() {
    w = fake.world()
    w = fake.file(w, "sales.txt", "120")
    w = fake.clock(w, 1000)
    w = fake.site(w, "shop.com:80", (asked) => fake.page(200, "9.99"))
    r = fake.run(w, () => report())
    print(fake.read(r, "out.txt"))
    print(fake.read(r, "price.txt"), fake.now(r))
    print(file_exists("out.txt"))
}
```

`lyn examples/fake.lyn` printed:

```text
1000: 120
9.99 61000
false
```

| Call | What it does |
|---|---|
| `fake.world()` | a world with nothing in it but the folders `/`, `/tmp`, `/etc` and `/fake`, the one where the program is |
| `fake.file(w,path,has)` | with that file, a text or `Bytes`, and its folders |
| `fake.folder(w,path)` | with that folder |
| `fake.clock(w,ms)` | the clock says `ms` when the program begins. Without it, it begins at the time of now |
| `fake.site(w,"api.com:80",f)` | who connects there talks to `f`: it gets the text that was sent, and gives the answer, a text or `Bytes`. `fake.site_bytes` gives `f` the `Bytes` |
| `fake.page(status,text)` | an answer of HTTP, for a site of the web |
| `fake.run(w,f)` | `f` runs there > the world as it was left. `w` stays as it was |
| `fake.read(r,path)` `fake.read_bytes_of(r,path)` `fake.there(r,path)` `fake.names_in(r)` | what there is after it |
| `fake.now(r)` `fake.gave(r)` | the time there, and what `f` gave |

- Files: all that reads, writes, lists, moves or removes one works in memory, those of `std/sys.lyn` too. Nothing gets to the disk.
- The clock goes on only when the program sleeps or waits, and nobody waits for it: an hour takes no time. Tasks that sleep at once end in their order.
- The network: a name that is not a site is not found, and a port that nobody has refuses the connection. No socket is made.
- What is not in that world is a mistake, as in the true one: a file that is not there, a program that cannot be started. The true system is never asked instead.
- When `f` ends, the program is in the true world again. A mistake that ends the program inside of `f` says its line, as always, and ends the test.

It works for what goes through the system: the 6 numbers that each call to it has go to `std/fake.lyn` instead ([ASSEMBLY.md](ASSEMBLY.md)). Memory, the number of the process, chance
and the first three files (`print`, and what is read from the input) are the true ones.

What it does not do:

- `https` of `web.fetch` needs another process, and there is none. `http_get` of an `https` address does work: it gets the page of the site at port 443.
- A server: `net.listen` is refused.
- Links between files.
- The function of a site runs in the true world, with the clock of this one.
- Other tasks that go on while `fake.run` waits are in that world too.
