# Tool/agent fan-out streams (F-ML-07)

Non-blocking queues for tool results → agent consume. Distinct from F-PH-11 sensor `stream_*` and from blocking `chan_recv`.

| Fn | Role |
|----|------|
| `tool_stream_open()` | → stream id `I` |
| `tool_stream_emit(s,v)` | push one |
| `tool_stream_fanout(s,xs)` | push `List` (tool batch) |
| `tool_stream_poll(s)` | → `Option` (never blocks) |
| `tool_stream_len(s)` | pending count |

```bash
cargo test -p lyn --lib tool_stream::
lyn test corpus/tool_streams.lyn
```

Evidence: `crates/lyn/src/tool_stream.rs`.
