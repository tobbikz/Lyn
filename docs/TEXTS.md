# What a text costs

Some functions go along the whole text, and others only look at one place of it. A loop that calls one of the first kind for each letter costs the length of the text times itself: 3,000 letters are nine million steps.

`lyn tests/dogfood/text_cost.lyn show` prints this, in nanoseconds for one call:

| | 1,000 letters | 100,000 | 1,000,000 |
|---|---|---|---|
| **The same for any length** | | | |
| `str_len(s)` | 45 | 45 | 45 |
| `str_slice(s,i,i+1)` | 106 | 106 | 91 |
| `str_packed(s,i)` | 61 | 61 | 61 |
| `str_hex(s,i,1)` | 61 | 61 | 61 |
| `str_find(s,x)`, `x` near the start | 57 | 57 | 53 |
| `s=="abc"`, `s<"b"` | 53 | 53 | 53 |
| `push(xs,s)`, or any other place that keeps it | 76 | 76 | 76 |
| **As long as the text** | | | |
| `str_find(s,x)`, `x` is not there | 122 | 5,859 | 62,500 |
| `str_concat(s,x)` | 122 | 8,789 | 78,125 |
| `str_slice(s,0,n/2)`: as long as the piece | 137 | 4,882 | 39,062 |
| `str_trim(s)` | 244 | 13,671 | 140,625 |
| `str_lower(s)` | 488 | 46,875 | 500,000 |
| `str_replace(s,x,y)` | 1,220 | 125,000 | 1,250,000 |
| `str_split(s,"\n")` | 1,464 | 156,250 | 2,000,000 |

They were called through a function in a list, so some 40 of each number are of the call.

- The length of a long text is counted once, and kept until the next collection. That is why `str_len` and a slice cost the same for any length.
- `s=str_concat(s,x)` in a loop does not copy `s` each time: it grows where it is, when nobody else has that text. A million letters one by one took 5 ms. Another name for `s` in the loop ends that.
- A function may do it too: `s=add(s,x)`, with `f/add(s:S,x:S)>S{^str_concat(s,x)}`, does not copy `s` either, nor through many functions one inside another. 80,000 pieces through two functions took 5 ms (`tests/dogfood/text_moves.lyn`). It is so when `s` is not named again before it gets another value. When it is, as in `b=add(s,x)` and then `s`, `b` is a copy, and `s` is as it was.
- Many pieces go in a list and then `str_join`, which goes along them once.

## A loop that looks for the line k

This one begins again at the first letter for each line. For 60 lines of 50 letters that is 90,000 slices:

```text
%k~range(0,60){show(line(s,k))}
```

This one goes along the text once:

```text
%l~str_split(s,"\n"){show(l)}
```

`tests/dogfood/text_cost.lyn` fails when a function of the first part of the table gets slower with a longer text, or one of the second part costs more than its length.
