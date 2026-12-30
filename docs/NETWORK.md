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

1. **Transport.** `std/net.lyn` opens TCP: `net.dial`, `net.listen`, `net.accept`. `net.listen` is a server for this computer. `std/dns.lyn` asks a name by UDP, and by TCP when the answer does not fit. `std/net.lyn` has no Unix-domain socket.
2. **Framing.** `net.line` reads one line and stops at 16 MB: the comment in `std/net.lyn` says "No line is longer than 16 MB". `net.line_of` takes the limit as an argument. `net.need` reads an exact number of bytes.
3. **TLS.** `std/tls.lyn` is the client: TLS 1.3, and TLS 1.2 for a server that has nothing newer. It runs after the TCP connection is open.
4. **HTTP.** `std/http.lyn` sends one request on a connection that is already open. `std/web.lyn` fetches a URL.

A byte that arrives is a text from outside. `docs/MARKS.md` says it is born `Tn`. The signature of `net.line` says `>S`, and the mark still applies. Measured from the repository root with the binary built from this tree, a program that passes `net.line` to `read_file` ended with:

```text
lyn: E340: `read_file` takes a path, and here it gets what `ffi_str` brings from outside in net.text at /datos/Proyectos/wt/lyn-clear/std/net.lyn:216: a function that looks at it first, and whose head says >V[S,path], can let it in (in fn netpath.main) at /tmp/net1191/netpath.lyn:4
```

The test that a network read is born `Tn` is #1150, not this page.

## WebAssembly

A wasm target waits for the study in #729. A wasm VM written from the standard is not planned. This page does not start one.

## What this page does not do

It does not rewrite TLS. It does not add the mark test of #1150.
