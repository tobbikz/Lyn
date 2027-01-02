# What the built-in functions really do

Lyn had names that answered a fixed text whatever they got: `estop_interrupt()` gave a JSON that said `stub`, `quantum_job_status("x")` said
`completed`. The owner decided (#760, #761) that none of them gives an answer: `lyn --check` ends with `E330: ... does not exist yet: the name is
reserved`, and so does the program if it gets there. The names stay kept for the day when they are made.

`tests/dogfood/not_yet.lyn` asks each kept name, that it reads from the source. `no_constants.lyn` fails when a new built-in always says the same.
`real_answers.lyn` asks the ones that do something for two different things and compares both answers. Quantum gates, clocks and the like are there;
`str_*`, JSON, lists, `td_*`, `ffi_*`, `px_*` and ciphers have tests of their own.

## Names that are kept (186)

**Safety: none of these stopped, refused or proved anything** (23).
`estop_interrupt` `finance_kill_switch` `refuse_autonomous_treat` `refuse_uol_prompts` `dual_use_refuse` `wire_reject_embeddings` `sandbox_enter`
`sandbox_leave` `sandbox_grant` `sandbox_revoke` `sandbox_has` `sandbox_depth` `sandbox_active` `cap_block_enter` `cap_block_leave` `cap_delegate`
`sign` `sign_key` `sign_verify` `audit_verify` `total_prove` `macro_proof` `prune_proof`

**Cryptography after quantum computers: they took no text and no key, and gave the name of the algorithm. `std/pqc.lyn` is the real one** (10).
`pqc_hybrid_encaps` `pqc_kem_decaps` `pqc_kem_encaps` `pqc_keygen` `pqc_revoke` `pqc_rotate` `pqc_sign` `pqc_slh_sign` `pqc_slh_verify` `pqc_verify`

**Medicine, biology, climate, robotics, finance, law and more** (16).
`fhir_read_kit` `cds_suggest_kit` `medic_kits_list` `fasta_parse_kit` `dna_complement` `bio_kits_list` `climate_kits_list` `weather_api_kit`
`robotics_kits_list` `finance_kits_list` `ohlc_market_kit` `order_ticket_intent` `law_kits_list` `statute_ingest_kit` `future_domains_list`
`future_space_kit`

**Machine learning, statistics, other computers, other frameworks** (11).
`ml_available` `stats_available` `node_workers` `remote_sum` `world_strategy` `vqe_h2_kit` `qml_hybrid_kit` `fastapi_app_write` `flask_app_write`
`express_app_write` `af_dag_write`

**Quantum: other machines, noise, codes, drawings and costs** (116).
`active_space_helper` `adiabatic_schedule` `aer_sim` `amp_dump_caps` `amplitude_damp` `annealer_kit` `ansatz_hardware` `aws_braket` `azure_quantum`
`bb84_qkd_demo` `blind_qc_stub` `boson_sampling_stub` `calibration_schema` `circuit_cutting` `circuit_diff` `cirq_cloud` `classical_callback`
`classical_shadows` `clifford_t_cost` `cluster_state` `compile_ion_native` `compile_supercond_native` `crosstalk_model` `cryo_control_meta`
`cv_gaussian_stub` `decoder_kit` `density_matrix_stub` `depolarize` `distill_protocol` `distributed_sim` `drift_detect` `edu_notebook_pack`
`excited_state_kit` `f_qu_finalize` `fingerprint_toy` `ftqc_nongoal` `gpu_sv_backend` `grape_control_kit` `hamiltonian_pauli` `hhl_toy` `ibm_quantum`
`ionq_rigetti` `job_priority` `lattice_surgery` `layout_schedule` `leakage_model` `magic_state_iface` `mbqc_sketch` `mps_backend` `neutral_atom_kit`
`openfermion_kit` `param_shift_kit` `pennylane_kit` `phase_damp` `photonic_kit` `process_tomography_stub` `qaoa_maxcut_kit` `qasm_dataset_pack`
`qasm_fuzz_pack` `qmemory_buffer` `qpu_submit` `quantum_barrier` `quantum_basis_native` `quantum_bench_wall` `quantum_bloch` `quantum_ci_matrix`
`quantum_circ` `quantum_commute_optimize` `quantum_cost` `quantum_dd` `quantum_depth` `quantum_dump` `quantum_fidelity` `quantum_idle`
`quantum_job_replay` `quantum_job_save` `quantum_job_status` `quantum_network_stub` `quantum_noisy` `quantum_operators_doc` `quantum_optimize`
`quantum_pec` `quantum_pulse` `quantum_qasm` `quantum_qasm_ingest` `quantum_qiskit_json` `quantum_rb` `quantum_route` `quantum_schedule` `quantum_svg`
`quantum_t1_t2` `quantum_tenant_enter` `quantum_tenant_leave` `quantum_volume` `quantum_zne` `quil_cirq_import` `qutip_kit` `qwalk_demo`
`repeater_stub` `resource_estimator` `sabre_route` `shadow_tomo_kit` `shannon_demo` `shor9_stub` `spin_qubit_profile` `state_tomography_stub`
`superdense_demo` `surface_code_stub` `syndrome_zz` `teleport_intent` `trotterize` `tui_bloch_amp` `vendor_sim` `vqe_qaoa` `wire_cutting`
`zx_rewrite_kit`

**Other** (10).
`skill_compile` `prune_put` `prune_get` `prune_drop` `prune_len` `tui_layout` `tui_theme` `tui_live` `tui_push_key` `tui_poll_key`

And in `src/lang`: all that `bio`, `med`, `domains`, `doors`, `quantum` and `speed` had, and `tl.sandbox_ok`, `tl.equiv_ok`, `tr.sign`, `tr.rep`,
`ns.dry_ok`, `ns.cap_enter`, `ns.prune`, `ns.inspect`, `ns.latent_hit`, `hf.dry`, `hf.seed`, `ph.stream_n`, `ag.sandbox_note`, `ag.check_before_run`,
`ag.dense_ok`, `pl.available`, `pl.metrics`, `pl.fleet_ok`, `pl.prefer_lyn`, `pl.planetary`, `ml.available`, `ml.jvp`, `ml.device`, `ml.stream_poll`,
`ml.sample_uniform`, `ml.py_mean_door`, `stats.available`, `tensor.available`, `sql.available`, `sql.dry`, `llm_gate.available`, `xc.available`,
`xc.pain`, `xc.entropy`, `xc.reflex`.

## Names that do a part

| Name | What it does | What it does not do |
|---|---|---|
| `mem_put_acl`, `mem_acl`, `mem_acl_ok` | keep who a thing is for, and say whether somebody may read it | `mem_get` does not ask: it gives it to anybody |
| `audit_append`, `audit_root`, `audit_len` | a chain of sums of up to 64 texts: one that changes changes the last one | the sum (djb2) stops nobody who wants to deceive, and nothing is written outside of the process |
| `constitution_*` | keeps up to 16 texts with a name; when sealed, `constitution_set` is an error | nothing obeys them |
| `skill_register`, `skill_synth`, `skill_version`, `skill_caps`, `skill_has` | keep one skill: its name, version and what it says that it needs | a second one is E330. Nothing checks what it needs, and nothing runs it |
| `macro_register`, `macro_body`, `macro_activate`, `macro_active` | keep one macro and whether it is active | a second one is E330. No macro is put anywhere in a program |
| `degrade_*` | `degrade_route` gives the other name when the mode is `degraded` | nothing finds out by itself that something fails |
| `silence_*`, `reflex_*`, `stagnation_*`, `total_*`, `parasite_*`, `dissent_*` | count, and say whether a limit was reached | nothing stops when it is: who asks decides |
| `attention_fast`, `adrenaline_*`, `time_dilation_*`, `fractal_*`, `idle_dream`, `metabolic_*`, `lod_set` | keep a value and give it back (`lod_pick` chooses with it) | nothing goes faster, slower or in another way |
| `stack_new`, `stack_go`, `stack_gave`, `stack_free`, `stack_room` | a function on a stack of its own, that stops with `stack_go(0)` and goes on where it was. They are for `std/task.lyn` ([TASKS.md](TASKS.md)), which is what a program uses | they do not decide who runs, and a stack that waits forever stays |
| `sys_as(f,work)`, `sys_clock(ms)` | `work()` runs, and what it asks the system goes to `f`; the clock says `ms`. They are for `std/fake.lyn` ([FAKE.md](FAKE.md)), which is what a test uses | memory, who we are and the first three files do not go to `f` |
| `keep_new(v)`, `keep_get(k)`, `keep_free(k)` | a number for a value of any type, that lives until `keep_free`. They are for the channels of `std/task.lyn` | they do not see that a number is of a value that is gone when something else is there now |
| `gc_times(m,n)` | the ns of the last `n` collections, up to 8192, go to the memory `m`, 8 bytes each, the last one first. It gives how many | how many there were in all |
| `mem_rest()` | collects, and gives back to the system the memory that nobody has. It gives how many bytes of the heap that is ([MEMORY.md](MEMORY.md)) | what the program needs next comes from the system again. In Windows nothing goes back |
| `task_contract`, `run_task`, `try_task` | run a function that gives an I in a process of its own: one that fails there does not end this one. `budget` is how many steps it may do, with all that it calls: with one more, `run_task` is an error (E504) and `try_task` gives `null`. A step is a statement that runs, or a turn of a loop that has none; it is the same number with `LYN_OPT=0` and `--aot`. In a task the code goes as with `LYN_OPT=0`; the rest of the program pays nothing. `LYN_STEPS=N` is the same for a whole program ([GUEST.md](GUEST.md)). `@fuel{N}` counts the same steps: N for each call of its function, without those of what it calls | what it may touch is not limited, nor the time that it waits (`sleep_ms`, a server) or that one call of the language takes. `run_task` says that it failed, not why |
| `hallucinate_*`, `dream_*`, `paradox_*`, `devil_advocate` | keep a text, and what somebody said of it | nobody looks at whether it is true |
| `par_sum` | the sum of a list | it is not made in parallel |
| `quantum_coupling` | `cx` and `cnot` refuse two qubits that are not in it | `cz` and `swap` do not look at it, and nobody finds another way |
| `qalloc`, the gates, `measure`, `measure_shots`, `quantum_reset_qubit`, `quantum_spam` | a simulator of up to 3 qubits. A measure is a toss with the chances of the state; `random_seed` says where the tosses begin | no other noise, no machine |
| `vclock_*` | 8 clocks | a number over 7 is that of the rest by 8 |
| `sample_*`, `random_int` | numbers of a generator of 32 bits, that begins where `random_seed` says | they are not for secrets: `pqc.random` is |

## The marks: V, Inf and Tn (#833)

The design is [MARKS.md](MARKS.md): the mark is of the type, and all that it does is at `--check`. This is what each name is **when the program runs**.
`tests/dogfood/marks_today.lyn` has a program for each row.

| Name | What it gives when it runs | What it means for `--check` |
|---|---|---|
| `taint(x)` | x as it is, of any kind | the same type, as `Tn` |
| `infer(x)`, `assume(x)` | x as it is, of any kind | the same type, as `Inf`: a guess |
| `measure_inferred(q)` | 0 or 1, the one that a measure gives most likely, and it measures nothing | `Inf[I]` |
| `proc_run` | `CODE\|STDOUT` | `Tn[S]` |
| `sh_eval`, `sql_eval`, `pg_eval`, `sql_ask`, `pg_ask`, `html_eval`, `css_eval`, `http_get` | what the other one said | `Tn[S]` |
| `html_write`, `css_write` | the path that it got | the marks of that path |
| `oracle_add`, `py_math_isqrt`, `py_json_dumps_int` | the text of a number that is worked out here | digits, as `str_int` gives them. A built-in that the table of `marks.S` does not name counts as from outside |
| `hf.admit`, `pl.http_wire` | as `taint` | as `taint` |

These end with E330, that says what there is in their place:

| Name | Why it cannot be | What there is |
|---|---|---|
| `verify_gate`, `verified`, `epi_unwrap`, `hf.clear` | they gave `V`, or took a mark away, without looking at anything | a verifier: `f/file_name(s:Tn[S])>V[S,path]` |
| `boundary_admit(type,n)` | it did not look at the type | the same |
| `is_tainted`, `is_foreign`, `epi_tag`, `hf.tag`, `ns.verified_tag` | they looked at the letters of the text. When it runs there is no mark to look at | `lyn --check` says where something from outside gets to |
| `foreign(n)`, `hf.infer` | they wrote letters before the value | `taint(x)`, `infer(x)` |
| `infer_p(n,p)` | the chance was more letters | `infer(x)`, and its chance beside it, in a field of a record |

## Labels and provenance

Neither one is `V`, `Inf` or `Tn`: a label says who may see something, and provenance where it comes from (#695). Nothing of them was changed.

| Name | What it promises | What it does today | What it would need |
|---|---|---|---|
| `label(name,v)`, `label_unwrap(name)` | v has a level of secrecy | keep the last one only; the name of another one is an error | a mark of its own, of who may see it: not V nor Tn. It needs its own rule |
| `label_ok(name)` | v has that label | is it the name of the last one? | from the type |
| `label_of(name)` | the label of something | gives the text that it gets: it asks nothing | from the type, or it goes |
| `label_flows(a,b)` | may a go to b? | public < internal < secret, and any other name counts as secret: `label_flows("x","y")` is true | the same order, with declared levels: another name is an error |
| `label_ban(a,b)` | stops it when it may not | ends with E560 when a is over b. Nobody calls it by itself | `--check` calls it at each step |
| `provenance(...)`, `provenance_extend` | where something comes from | a record that who calls fills in. `parent` is the sum of the one before | #695: it is made by the ones that bring things in, not by who calls |
| `provenance_ok(p)` | it is good | is `source` a text with something in it? | does its chain hold? It proves nothing of who wrote it without a signature |
| `provenance_hash(p)` | who it is | a sum (FNV) of its five fields: anybody can find another one with the same | a hash that cannot be made on purpose (`std/hash`) |
| `provenance_wire`, `provenance_parse` | JSON and back | a `"` inside of a field gives a JSON that is broken. `parse` believes what any text says, and `provenance_ok` too | what comes by `parse` is Tn |
