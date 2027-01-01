# A page, all of it in Lyn

A page has three things: what is in it, how it looks and what it does. Here they are values and functions of a `.lyn`. Lyn says where each thing goes, and draws its letters and its pixels in a window of its own ([#1258](https://github.com/tobbikz/Lyn/issues/1258)). Nothing is written as HTML, CSS or JavaScript, not by you and not by Lyn.

## A first one

`count.lyn`, in the [easy form](EASY.md):

```easy
import page

struct State { int n }
enum Act { More, Less }

// what the state is after something happens
fn change(State s, Act a) {
    switch a {
        case More { return State(s.n + 1) }
        case Less { return State(s.n - 1) }
    }
}

// what the page is with a state
fn view(State s) {
    return page.box([page.row(), page.level(), page.gap(12), page.pad(24)], [
        page.button("-", Less, []),
        page.words("{s.n}", [page.size(24), page.bold()]),
        page.button("+", More, [])
    ])
}

public fn app() { return page.app("Count", [page.back("#ffffff")], State(0), change, view) }
```

```sh
lyn page count.lyn
```

`examples/page_tasks.lyn` is a page of tasks: it writes, adds, marks, removes and chooses.

- `State` is what the page knows, and `Act` is what can happen in it.
- `change` gives the next state, and `view` the page of a state. They touch nothing, so a test calls them with no window.
- A page that ends with an error says which one in its place, and its window stays.

A program that has its page inside calls `screen.run(app())`.

## What is in it

| | |
|---|---|
| places | `box` `body` `header` `footer` `section` `menu` `list` `item` |
| texts | `text` `words` `paragraph` `title(level,..)` `code` `table` |
| what somebody uses | `button` `field` `secret` `area` `check` `choice` `form` `send` `link` |
| a picture | `image(way,says,looks)`, a PNG of its server or of its folder. With one side said, the other one keeps its shape |
| the same node, and | `keyed(key,n)` which one it is among its brothers · `called(name,n)` its name for who does not see it · `pressed(act,n)` what it does |

What is in a place goes one thing below the other, and with `row()` one beside the other.

A text is always a text: `<b>` is seen as `<b>`, as nobody reads it as something else.

`button`, `check`, `form` and `pressed` take an act. `field`, `secret`, `area` and `choice` take a function that gets what is written and gives the act. One of these that says nothing of its colours, its line or its room has plain ones.

The keys work too: Tab and Shift+Tab, Enter, the space, the arrows, Page Up and Page Down, Home and End. In a field, also Ctrl+C, X, V, A, Z and Y. A text that is not in a field is marked with the mouse, or all of it with Ctrl+A, and Ctrl+C copies it as it was written. Ctrl+F looks for a word: Enter goes to the next one and Escape ends.

## How it looks

A style is a value. The numbers are units: a pixel, or more on a dense screen. A name for some of them is a function:

```lyn
m/looks
i/page
i/screen
i/win
f/blue()>L[Look]{^page.looks([page.pads(10,16),page.round(8),page.back("#1f6feb"),page.hover([page.back("#1858c4")])])}
f/view(_s:I)>Node{^page.box([page.row(),page.gap(8),page.pad(4)],[page.box([blue(),page.wide(100)],[]),page.box([blue(),page.grow()],[])])}
f/main()>U/io,fs{
  s:=screen.new(win.headless(400,300),page.app("Two",[],0,|s,_a|s,view))
  print(screen.says(s))
}
```
```text
box 0,0 400x28
  box 4,4 100x20
  box 112,4 284x20
```

`screen.says` gives what is seen as a text: what it is, its place from the corner of what has it, and its size. With `screen.step` and the events of `std/win.lyn`, a test uses a page with no window (`tests/dogfood/page_screen.lyn`).

| | |
|---|---|
| where | `pad` `pads` `away` `below` `middle` `wide` `tall` `wide_most` `tall_least` `full` `row` `column` `grid` `gap` `wrap` `grow` `apart` `centre` `level` `moves` `hidden` |
| colour and line | `back` `ink` `line` `line_below` `round` `shadow` |
| letters | `size` `bold` `crossed` `fixed` `text_centre` `text_end` `hand` |
| when | `hover` `focus` `active` `narrow(n,..)` |

A name written wrong does not pass `lyn --check`. A colour is `#rgb`, `#rrggbb` or `#rrggbbaa`, and any other text ends with `E503`.

## From a server

A server of Lyn has a page as any other answer:

```easy
import serve

fn main() {
    tasks = read_file("tasks.lyn")
    switch serve.open(8080) {
        case Ok(s) { serve.run(s, [serve.on("GET", "/tasks.lyn", (q) => serve.page(q, tasks))]) }
        case Err(e) { print(e) }
    }
}
```

`lyn page lyn://example.org/tasks.lyn` opens it. `lyn://` is https, and http only in this same computer. `examples/page_server.lyn` is such a server.

That page is a program that somebody else wrote, so it runs as a [guest](GUEST.md): the kernel gives it no files and no net, and it has 512 MB of memory. It is one file, with modules of Lyn only. A link of it goes to a page of the same server or to another `lyn://`, never to a file of this computer.

## Asking the server

A page says what it waits for with each state, in a function beside `change` and `view`:

```easy
import page

struct State { list<string> notes, string saving, int saved }
enum Act { Got(Answer), Saved(Answer), Again }

fn change(State s, Act a) {
    switch a {
        case Got(r) { return State(split(r.text, "\n"), s.saving, s.saved) }
        case Saved(r) { return State(s.notes, "", s.saved + 1) }
        case Again { return State(s.notes, s.saving, s.saved + 1) }
    }
}

fn asks(State s) {
    out = [page.ask("notes {s.saved}", "/notes", (r) => Got(r)), page.wait("every 5 s", 5000, Again)]
    if s.saving != "" { out = push(out, page.tell("save {s.saved}", "/notes", s.saving, (r) => Saved(r))) }
    return out
}

fn view(State s) { return page.list([], list_map(s.notes, (x) => page.item([], [page.words(x, [])]))) }

public fn app() { return page.asking(page.app("Notes", [], State([], "", 0), change, view), asks) }
```

| | |
|---|---|
| `ask(key,way,act)` | what the server has at `way` |
| `tell(key,way,body,act)` | sends `body` there, with POST |
| `wait(key,ms,act)` | `act` each time that so many ms go by |

- One whose `key` was not there before begins, and one that is not there any more is left. So nothing is asked twice, and another number in the key asks again.
- `act` takes an `Answer{status text}` and gives the act. `status` is 0 when there was no answer, and `text` says why. One takes 30 seconds and 8 MB at most.
- The window goes on meanwhile.
- A page of a server asks only that server, and any other address is an answer with 0. A page of this computer may ask any `https://` or `http://`.

`examples/page_notes.lyn` and `examples/page_notes_server.lyn` are both sides: notes that are kept in a file, with a picture. `serve.file("image/png","a.png")` is how a server gives a file that is not text.

```sh
lyn examples/page_notes_server.lyn notes.txt 8080
lyn page lyn://127.0.0.1:8080/notes_page.lyn
```

## And the browsers

A browser only runs JavaScript and WebAssembly, and WebAssembly does not reach the page without JavaScript. So a page of Lyn is not drawn inside of a browser. The two talk by address:

- `lyn page --links`, once: a link `lyn://` of a browser opens here.
- `https://example.org/tasks.lyn` in a browser also opens here: `serve.page` answers a browser with a redirection to `lyn://example.org/tasks.lyn`, and with no page of HTML. The browser asks first if it may open it.
- A link of a page to `https://` opens the browser of who uses it.

Who has no Lyn sees nothing with that address: they need to install it first.

## How long an act takes

From the press until its pixels are made, with what `change` and `view` do and where each thing goes. The mean of 21, in a window of 900 by 640:

```text
1000 tasks: an act takes 31 ms, and a turn of the wheel 8 ms
50 tasks: an act takes 9 ms, and a turn of the wheel 8 ms
1000 tasks in another process: an act takes 43 ms
```

They are `lyn tests/dogfood/page_screen.lyn 1000` and `50`, and `lyn tests/dogfood/page_far.lyn 1000`. What has a `keyed` name and is the same is not calculated again, and what is out of the window is not drawn.

## What is not here yet

- An address for each part of a page, and a header of its own in what it asks, as a login with a token needs.
- JPEG and other pictures, slanted letters, a colour that changes little by little, and what stays at the top while the page moves.
- What a screen reader needs: it reads nothing of this window.
- Pages of a server and links `lyn://` in Windows, as only Linux can hold a guest so far. Phones.
