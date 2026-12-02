# Zap → Lyn migration % (honest)

Two bars — do not mix them.

## A) Daily-loop delete gate (PG Studio)

Checklist: [DELETE_RUST_CHECKLIST.md](DELETE_RUST_CHECKLIST.md) required rows.

| Metric | Value |
|--------|-------|
| Required rows live | **14 / 14** |
| **Daily-loop %** | **~100%** for Postgres dogfood |

Enough to archive Rust Zap for the DBA daily path (manual smoke still recommended).

## B) “Complete Zap” (all Rust product surface)

Includes FILEMAP stubs (git/lsp/dap/nvim/agents/…), remaining engines (mssql/ch/redis/…), schema-diff/charts, full mysql/sqlite Admin parity with Rust Zap.

| Bucket | Estimate |
|--------|----------|
| Studio daily (A) | done |
| mysql/sqlite Explorer+Admin slim | **in progress / partial** (~half of deferred SQL trees) |
| Other SQL/NoSQL engines | mostly missing |
| Full IDE crates | intentionally stub / out of delete gate |

**Complete-Zap % (rough):** **~40–50%** of the old Rust workspace surface (Admin mysql/sqlite deepened this pass).  
**Studio-dogfood % (what we optimize for):** **~90–95%** (PG strong; mysql/sqlite exec+catalog+deeper Admin).

## Host-exit slice (zap-host Rust → Lyn)

| Slice | Status |
|-------|--------|
| `compare.rs` engine stubs | **gone** — Lyn `ide_db_compare` + pack/grid IO remains on host |
| `db` / `studio` / `tree` | still Rust (bar `host-exit` **NOT MET**) |

## What still moves the needle

1. Next engines (mssql/ch/…) only if dogfood needs them  
2. Schema diff engine body in Lyn (stub API live; packs/sql next) / charts  
3. Thin `packs` / `admin_tree` then `db`/`studio`/`tree`  
4. Do **not** count IDE stubs (git/lsp/dap) toward Studio % — those are a separate product bar
