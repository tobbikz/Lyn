# Network layers

Lyn runs on Linux and Windows x86_64. The kernel keeps the drivers and the link layer. Lyn does not write a network driver.

```mermaid
flowchart TB
  Card[the kernel: card, link, sockets] --> Tcp["std/net.lyn: TCP"]
  Tcp --> Line[one line, or an exact number of bytes]
  Line --> Tls["std/tls.lyn"]
  Tls --> Http["std/http.lyn and std/web.lyn"]
  Http --> Mark[the bytes are Tn]
```

## What the kernel keeps

- The network card, the link layer, and the routing of packets.
- The system calls that open a socket, bind, listen, accept, connect, send and receive.

## What Lyn writes

On top of those system calls, in this order:

1. **Transport.** `std/net.lyn` opens TCP: `net.dial`, `net.listen`, `net.accept`. `net.dial_out` is `net.dial` for a name that somebody else said: it refuses this computer and the addresses of the network where it is (`ip.inner`). `net.listen` is a server for this computer, and `net.listen_on` one for the others too. `std/dns.lyn` asks a name by UDP, and by TCP when the answer does not fit. `std/net.lyn` has no Unix-domain socket.
2. **Framing.** `net.line` reads one line of at most 16 MiB ([below](#how-long-a-line-may-be)). `net.line_of` takes the limit as an argument. `net.need` reads an exact number of bytes.
3. **TLS.** `std/tls.lyn` is the client: TLS 1.3, and TLS 1.2 for a server that has nothing newer. It runs after the TCP connection is open.
4. **HTTP.** `std/http.lyn` sends one request on a connection that is already open. `std/web.lyn` fetches a URL.

## What a read brings

A byte that arrives is a text from outside. The heads in `std/` say `S`, and `--check` follows the value as `Tn` all the same ([MARKS.md](MARKS.md)). The mark is born where `std/net.lyn` makes a text of the bytes, with `ffi_str` in `net.text`.

| Read | Type in its head | Mark |
|---|---|---|
| `net.line(h:I)>S/io` | `S` | `Tn` |
| `net.line_of`, `net.text`, `net.rest` | `S` | `Tn` |
| `net.read_bytes(h,n)`, `net.rest_bytes(h)` | `Bytes` | `Tn` |
| `http.ask(...)` and `web.fetch(...)` | `Result[Page,S]`, with `Page{status:I body:S}` | `Tn` in `body` and in the `Err` |
| `http_get(url)` | `S` | `Tn` |
| `ai.ask(...)` | `Result[S,S]` | `Inf` |

`net.read_bytes(h,n)` gives the next `n` bytes, also those that are 0, and none when they did not come: `net.lost(h)` says so. `net.write_bytes(fd,b)` sends all of `b`, or gives `false`.

The way of such a value is: read it, parse it, verify it, use it. Parsing keeps the mark, also through `str_split`, `str_trim` and `json_parse`. A verifier lets it through for one use.

```lyn
m/netpath
i/net
f/main()>U/io,fs,net{
  fd:=or_else(net.dial("127.0.0.1",9000,2000),0)
  name:=net.line(net.reader(fd,2000))
  print(read_file(name))
}
```

`lyn --check netpath.lyn` ended with this, where `ROOT` was the folder of Lyn:

```text
lyn: E340: `read_file` takes a path, and here it gets what `ffi_str` brings from outside in net.letters at ROOT/std/net.lyn:319: a function that looks at it first, and whose head says >V[S,path], can let it in (in fn netpath.main) at netpath.lyn:6
```

`lyn tests/dogfood/marks_network.lyn` starts a server on this computer. For `net.line`, `http.ask`, `web.fetch` and `http_get` it shows that `--check` refuses the value at a path, SQL, a command and a page, accepts it at a path after a verifier for `V[S,path]`, and still refuses it at the other three. Then it runs those programs and reads what the server sent.

### How long a line may be

`net.line` reads a line of at most 16 MiB (16,777,216 bytes). Past that size it gives `""`, `net.lost(h)` is `true` and `net.gone(h)` is 3. Nothing more is read from that reader. `net.line` also gives `""` for an empty line and at the end, so `net.gone` is what tells them apart. The same test reads both lengths.

## WebAssembly

A wasm target waits for the study in #729. A wasm VM written from the standard is not planned. This page does not start one.

## What this page does not do

It does not rewrite TLS.
