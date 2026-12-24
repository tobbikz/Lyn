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
| `task_contract`, `run_task`, `try_task` | run a function that gives an I in a process of its own: one that fails there does not end this one | `budget` is kept and limits nothing: a function that never ends does not end. What it may touch is not limited either |
| `hallucinate_*`, `dream_*`, `paradox_*`, `devil_advocate` | keep a text, and what somebody said of it | nobody looks at whether it is true |
| `par_sum` | the sum of a list | it is not made in parallel |
| `quantum_coupling` | `cx` and `cnot` refuse two qubits that are not in it | `cz` and `swap` do not look at it, and nobody finds another way |
| `qalloc`, the gates, `measure`, `measure_shots`, `quantum_reset_qubit`, `quantum_spam` | a simulator of up to 3 qubits. A measure is a toss with the chances of the state; `random_seed` says where the tosses begin | no other noise, no machine |
| `vclock_*` | 8 clocks | a number over 7 is that of the rest by 8 |
| `sample_*`, `random_int` | numbers of a generator of 32 bits, that begins where `random_seed` says | they are not for secrets: `pqc.random` is |

## The marks of today: V, Inf, Tn, labels and provenance (#833)

This list is where the design of #833 begins. Nothing here was changed. `tests/dogfood/marks_today.lyn` has a program for each row.

What the owner decided: only a function that is **declared** as a verifier can give the mark, and each verification is for **one use**: a text
verified for a question of SQL is not verified for the name of a file. The last column says what each one would be then. It is a proposal, except
those two rules.

| Name | What it promises | What it does today | Under the decision |
|---|---|---|---|
| `taint(x)` | x came from outside | puts `Tn|` before a text or an I. One that begins with `Tn|`, `V|` or `Inf|` stays as it is: `taint("V|a")` is `V|a`, so who writes the text chooses its mark | takes any value and gives `Tn[T]`, always. It cannot lower to V, and the text does not change |
| `is_tainted(x)`, `is_foreign(x)` | is it from outside? | does the text begin with `Tn|`? `is_tainted("x"+taint("a"))` is false, and a text of anybody that begins so is true | `--check` knows it from the type; at run time only for what JSON or `L` brings |
| `foreign(n)` | an I from outside | the text `Tn|n`: it is no I any more | the same as `taint`: one of them is enough |
| `boundary_admit(type,n)` | lets in what has that type | does not look at the type: always `Tn|n` | a declared verifier, if it looks: gives V for the use that it is declared for. Else it goes |
| `epi_tag(x)` | which mark it has | `Tn`, `V`, `Inf` or `-`, from the letters at the start | says the type; nothing decides with it |
| `epi_unwrap(s)` | the text without its mark | takes away any of the three, `Tn|` too, and says nothing of it | of a V, for its use, gives the text. Of a Tn it is an error: only a verifier can |
| `verify_gate(s)` | somebody looked, and it is good | changes `Tn|` for `V|` and looks at nothing. A text without mark, or `Inf|`, stays as it is | it cannot be: it is not declared and has no use. It goes, or is the word that declares a verifier |
| `verified(n)` | n is verified | the text `V|n`, for any n of anybody | only inside of a declared verifier |
| `assume(n)`, `infer(n)` | n is a guess | the text `Inf|n` | gives `Inf[T]`: it does not go where V is asked for. A verifier can raise it, for one use |
| `infer_p(n,p)` | a guess with a chance | the text `Inf|n|p=p`, where p is an I. `epi_unwrap` leaves `n|p=p` | `Inf[T]` with its chance beside, an F from 0 to 1 |
| `V[T]`, `Inf[T]`, `Tn[T]` in a function | the argument, or what it gives, has that mark | nothing asks for it: `f/g(s:V[S])` takes `"a"` and `taint("a")`, and `f/g()>Tn[S]` can give `"a"` | the rule itself: `V[S,sql]` or as it is written then, is asked for where it hurts (`sql_eval`, `sh_eval`, a path) |
| `proc_run`, `sh_eval`, `sql_eval`, `pg_eval`, `sql_ask`, `pg_ask`, `html_eval`, `css_eval`, `http_get` | what they give comes from outside | text with `Tn|` before | `Tn[S]`, without letters in the text |
| `read_file`, `args`, `env_get`, `json_parse`, `std/net`, `std/web` | (nothing) | **no mark at all**, and it comes from outside just the same | `Tn` too: #833 has to decide each one, as it touches every program |
| `write_file`, `sql_eval`, `sh_eval`, `proc_run`: the places that hurt | (nothing) | take a text with `Tn|` and write or run those letters as well | ask for V for their own use: path, sql, shell, program |
| `sql_ask`, `pg_ask`: their values | a value cannot change the question | true, and tested (`sql_ask.lyn`). A mark is not looked at: the letters `Tn|` get to the base | take Tn: this is the way that needs no verifier |
| `oracle_add`, `py_math_isqrt`, `py_json_dumps_int` | from Python or from a port | our own sums, with `Tn|` before: nothing came from outside | they say nothing true with the mark: without it, or gone |
| `measure_inferred(q)` | a measure, verified | `V|0` or `V|1`: what is most likely, without a toss | `Inf[I]`: it is a guess |
| `label(name,v)`, `label_unwrap(name)` | v has a level of secrecy | keep the last one only; the name of another one is an error | a mark of its own, of who may see it: not V nor Tn. It needs its own rule |
| `label_ok(name)` | v has that label | is it the name of the last one? | from the type |
| `label_of(name)` | the label of something | gives the text that it gets: it asks nothing | from the type, or it goes |
| `label_flows(a,b)` | may a go to b? | public < internal < secret, and any other name counts as secret: `label_flows("x","y")` is true | the same order, with declared levels: another name is an error |
| `label_ban(a,b)` | stops it when it may not | ends with E560 when a is over b. Nobody calls it by itself | `--check` calls it at each step |
| `provenance(...)`, `provenance_extend` | where something comes from | a record that who calls fills in. `parent` is the sum of the one before | #695: it is made by the ones that bring things in, not by who calls |
| `provenance_ok(p)` | it is good | is `source` a text with something in it? | does its chain hold? It proves nothing of who wrote it without a signature |
| `provenance_hash(p)` | who it is | a sum (FNV) of its five fields: anybody can find another one with the same | a hash that cannot be made on purpose (`std/hash`) |
| `provenance_wire`, `provenance_parse` | JSON and back | a `"` inside of a field gives a JSON that is broken. `parse` believes what any text says, and `provenance_ok` too | what comes by `parse` is Tn |
| `scar_share(path,why)` | shares what failed | keeps the path and gives it back, without a mark; the second argument is not kept | no mark: it is one of the stores |
| `hf.admit`, `hf.infer`, `hf.clear`, `hf.tag`, `ns.verified_tag`, `pl.http_wire`, `pl.*` that call others (src/lang) | as those that they call | call `taint`, put `Inf|`, call `verify_gate`, `epi_tag`; the text `V` | go with the ones that they call |

What the list shows, for the design:

1. The mark is three letters in the text. So anybody can write it, joining loses it, and it gets into files, bases and commands.
2. The mark goes up without anybody looking: `verify_gate`, `verified`, `epi_unwrap`, and `taint` of a text that says `V|`.
3. What brings the most from outside (`read_file`, `args`, `json_parse`, the network) has no mark.
4. No place that hurts asks for one.
5. There is nowhere to say for what use something was verified: `V[T]` has room for a type only. That is syntax, and needs its design first.
6. `label_*` is another question (who may see it), and `provenance_*` another one (where it comes from): neither one is V, Inf or Tn.
