//! Tiny CPU state-vector simulator. Backend for effect `quantum`.
//!
//! Default cap = 3 qubits. Policy ladder via `LYN_QUANTUM_MAX_QUBITS` ∈ {3,8,16,24}.
//! Amps grow as 2^n; raising past 16 needs `LYN_QUANTUM_ALLOW_LARGE=1` (memory guard).
//! Gate+alloc ops burn hard `quota` when set (pair with `@fuel` at the statement layer).

use std::cell::RefCell;
use std::f64::consts::{FRAC_1_SQRT_2, FRAC_PI_4};

use crate::error::{Error, Result};

const DEFAULT_MAX_QUBITS: usize = 3;
/// Soft amp ceiling without ALLOW_LARGE (~16 qubits → 65 536 amps).
const MEMORY_GUARD_QUBITS: usize = 16;

fn configured_max_qubits() -> usize {
    match std::env::var("LYN_QUANTUM_MAX_QUBITS") {
        Ok(s) => match s.trim().parse::<usize>() {
            Ok(n) if matches!(n, 3 | 8 | 16 | 24) => n,
            _ => DEFAULT_MAX_QUBITS,
        },
        Err(_) => DEFAULT_MAX_QUBITS,
    }
}

fn allow_large() -> bool {
    matches!(
        std::env::var("LYN_QUANTUM_ALLOW_LARGE").as_deref(),
        Ok("1") | Ok("true") | Ok("TRUE") | Ok("yes")
    )
}

fn meter() -> Result<()> {
    crate::quota::burn("quantum")
}

#[derive(Clone, Copy, Debug)]
struct C {
    re: f64,
    im: f64,
}

impl C {
    fn zero() -> Self {
        Self { re: 0.0, im: 0.0 }
    }
    fn one() -> Self {
        Self { re: 1.0, im: 0.0 }
    }
    fn i() -> Self {
        Self { re: 0.0, im: 1.0 }
    }
    fn cis(theta: f64) -> Self {
        Self {
            re: theta.cos(),
            im: theta.sin(),
        }
    }
    fn add(self, o: Self) -> Self {
        Self {
            re: self.re + o.re,
            im: self.im + o.im,
        }
    }
    fn mul(self, o: Self) -> Self {
        Self {
            re: self.re * o.re - self.im * o.im,
            im: self.re * o.im + self.im * o.re,
        }
    }
    fn scale(self, s: f64) -> Self {
        Self {
            re: self.re * s,
            im: self.im * s,
        }
    }
    fn norm2(self) -> f64 {
        self.re * self.re + self.im * self.im
    }
}

#[derive(Clone)]
struct Sim {
    n: usize,
    amps: Vec<C>,
    gate_count: u64,
    /// Sequential depth (no parallel packing yet) — equals gate_count after gates.
    depth: u64,
    /// Recorded gate list (`Circ` dogfood) for QASM emit / IR.
    circ: Vec<String>,
    /// When set, apply tiny depolarizing after 1q gates (noisy_sim).
    noisy: bool,
    noise_p: f64,
    /// Readout / SPAM flip probability (deterministic: flip if p > 0.5).
    spam_p: f64,
    /// Thermal T1/T2 (µs toy units) for idle damp.
    t1: f64,
    t2: f64,
    /// Coupling map edges (unordered pairs). Empty = all-to-all.
    coupling: Vec<(u8, u8)>,
    /// Last job result JSON (offline replay).
    last_job: String,
    /// Debugger: error on measure when set.
    break_on_measure: bool,
}

impl Sim {
    fn new() -> Self {
        Self {
            n: 0,
            amps: vec![C::one()],
            gate_count: 0,
            depth: 0,
            circ: Vec::new(),
            noisy: false,
            noise_p: 0.01,
            spam_p: 0.0,
            t1: 100.0,
            t2: 80.0,
            coupling: Vec::new(),
            last_job: String::new(),
            break_on_measure: false,
        }
    }

    fn coupled(&self, a: u8, b: u8) -> bool {
        if self.coupling.is_empty() {
            return true;
        }
        let (lo, hi) = if a < b { (a, b) } else { (b, a) };
        self.coupling.iter().any(|&(x, y)| x == lo && y == hi)
    }

    fn dim(&self) -> usize {
        1usize << self.n
    }

    fn tick(&mut self) {
        self.gate_count += 1;
        self.depth += 1;
    }

    fn record(&mut self, op: impl Into<String>) {
        self.circ.push(op.into());
    }

    fn alloc(&mut self) -> Result<u8> {
        let max = configured_max_qubits();
        if self.n >= max {
            return Err(Error::Runtime {
                message: format!(
                    "E545: quantum sim supports at most {max} qubits (LYN_QUANTUM_MAX_QUBITS∈{{3,8,16,24}}; kit for more)"
                ),
            });
        }
        let next_n = self.n + 1;
        if next_n > MEMORY_GUARD_QUBITS && !allow_large() {
            return Err(Error::Runtime {
                message: format!(
                    "E545: memory guard — {next_n} qubits needs LYN_QUANTUM_ALLOW_LARGE=1 (2^n amps)"
                ),
            });
        }
        let id = self.n as u8;
        let mut next = vec![C::zero(); self.dim() * 2];
        for (i, a) in self.amps.iter().enumerate() {
            next[i] = *a;
        }
        self.amps = next;
        self.n += 1;
        self.record(format!("qreg[{id}]"));
        self.tick();
        Ok(id)
    }

    fn need_q(&self, q: u8) -> Result<usize> {
        let q = q as usize;
        if q >= self.n {
            return Err(Error::Runtime {
                message: format!("E546: bad qubit id {q} (allocated 0..{})", self.n),
            });
        }
        Ok(q)
    }

    fn h(&mut self, q: u8) -> Result<()> {
        self.record(format!("h q[{q}]"));
        self.gate1(q, |a0, a1| {
            (
                a0.scale(FRAC_1_SQRT_2).add(a1.scale(FRAC_1_SQRT_2)),
                a0.scale(FRAC_1_SQRT_2).add(a1.scale(-FRAC_1_SQRT_2)),
            )
        })?;
        self.after_1q(q)
    }

    fn x(&mut self, q: u8) -> Result<()> {
        self.record(format!("x q[{q}]"));
        self.gate1(q, |a0, a1| (a1, a0))?;
        self.after_1q(q)
    }

    fn y(&mut self, q: u8) -> Result<()> {
        self.record(format!("y q[{q}]"));
        self.gate1(q, |a0, a1| {
            let ni = C { re: 0.0, im: -1.0 };
            let i = C::i();
            (a1.mul(ni), a0.mul(i))
        })?;
        self.after_1q(q)
    }

    fn z(&mut self, q: u8) -> Result<()> {
        self.record(format!("z q[{q}]"));
        self.gate1(q, |a0, a1| (a0, a1.scale(-1.0)))?;
        self.after_1q(q)
    }

    fn s(&mut self, q: u8) -> Result<()> {
        self.record(format!("s q[{q}]"));
        self.gate1(q, |a0, a1| (a0, a1.mul(C::i())))?;
        self.after_1q(q)
    }

    fn t_gate(&mut self, q: u8) -> Result<()> {
        self.record(format!("t q[{q}]"));
        let phase = C {
            re: FRAC_PI_4.cos(),
            im: FRAC_PI_4.sin(),
        };
        self.gate1(q, |a0, a1| (a0, a1.mul(phase)))?;
        self.after_1q(q)
    }

    fn rx(&mut self, q: u8, theta: f64) -> Result<()> {
        self.record(format!("rx({theta}) q[{q}]"));
        let c = (theta / 2.0).cos();
        let s = (theta / 2.0).sin();
        let m_i_s = C { re: 0.0, im: -s };
        self.gate1(q, |a0, a1| {
            (
                a0.scale(c).add(a1.mul(m_i_s)),
                a0.mul(m_i_s).add(a1.scale(c)),
            )
        })?;
        self.after_1q(q)
    }

    fn ry(&mut self, q: u8, theta: f64) -> Result<()> {
        self.record(format!("ry({theta}) q[{q}]"));
        let c = (theta / 2.0).cos();
        let s = (theta / 2.0).sin();
        self.gate1(q, |a0, a1| {
            (
                a0.scale(c).add(a1.scale(-s)),
                a0.scale(s).add(a1.scale(c)),
            )
        })?;
        self.after_1q(q)
    }

    fn rz(&mut self, q: u8, theta: f64) -> Result<()> {
        self.record(format!("rz({theta}) q[{q}]"));
        let p0 = C::cis(-theta / 2.0);
        let p1 = C::cis(theta / 2.0);
        self.gate1(q, |a0, a1| (a0.mul(p0), a1.mul(p1)))?;
        self.after_1q(q)
    }

    fn gate1(&mut self, q: u8, f: impl Fn(C, C) -> (C, C)) -> Result<()> {
        let q = self.need_q(q)?;
        let bit = 1usize << q;
        let mut out = self.amps.clone();
        for i in 0..self.dim() {
            if i & bit != 0 {
                continue;
            }
            let j = i | bit;
            let (n0, n1) = f(self.amps[i], self.amps[j]);
            out[i] = n0;
            out[j] = n1;
        }
        self.amps = out;
        self.tick();
        Ok(())
    }

    /// Auto-noise after 1q gates when `noisy_sim` on (silent Kraus damp; no circ row).
    fn after_1q(&mut self, q: u8) -> Result<()> {
        if self.noisy && self.noise_p > 0.0 {
            let scale = (1.0 - self.noise_p).sqrt();
            let qq = self.need_q(q)?;
            let bit = 1usize << qq;
            for i in 0..self.dim() {
                if i & bit == 0 {
                    let j = i | bit;
                    self.amps[j] = self.amps[j].scale(scale);
                }
            }
        }
        Ok(())
    }

    /// Amplitude damping (E0 Kraus path): |1⟩ → √(1-γ)|1⟩.
    fn amplitude_damp(&mut self, q: u8, gamma: f64) -> Result<()> {
        let g = gamma.clamp(0.0, 1.0);
        let scale = (1.0 - g).sqrt();
        self.record(format!("amplitude_damp({g}) q[{q}]"));
        self.gate1(q, |a0, a1| (a0, a1.scale(scale)))
    }

    /// Phase damping: damp |1⟩ amplitude by √(1-λ).
    fn phase_damp(&mut self, q: u8, lambda: f64) -> Result<()> {
        let l = lambda.clamp(0.0, 1.0);
        let scale = (1.0 - l).sqrt();
        self.record(format!("phase_damp({l}) q[{q}]"));
        self.gate1(q, |a0, a1| (a0, a1.scale(scale)))
    }

    /// Depolarizing toy: phase_damp(p) then amplitude_damp(p).
    fn depolarize(&mut self, q: u8, p: f64) -> Result<()> {
        let p = p.clamp(0.0, 1.0);
        self.record(format!("depolarize({p}) q[{q}]"));
        // Avoid double-record/tick noise recursion: apply Kraus directly.
        let scale = (1.0 - p).sqrt();
        self.gate1(q, |a0, a1| (a0, a1.scale(scale)))?;
        let g = p;
        let scale2 = (1.0 - g).sqrt();
        self.gate1(q, |a0, a1| (a0, a1.scale(scale2)))
    }

    fn cnot(&mut self, control: u8, target: u8) -> Result<()> {
        let c = self.need_q(control)?;
        let t = self.need_q(target)?;
        if c == t {
            return Err(Error::Runtime {
                message: "E546: cnot control and target must differ".into(),
            });
        }
        if !self.coupled(control, target) {
            return Err(Error::Runtime {
                message: format!(
                    "E546: cx q[{control}],q[{target}] not on coupling map (route/swap first)"
                ),
            });
        }
        self.record(format!("cx q[{control}],q[{target}]"));
        let cbit = 1usize << c;
        let tbit = 1usize << t;
        let mut next = vec![C::zero(); self.dim()];
        for i in 0..self.dim() {
            let j = if i & cbit != 0 { i ^ tbit } else { i };
            next[j] = next[j].add(self.amps[i]);
        }
        self.amps = next;
        self.tick();
        Ok(())
    }

    fn cz(&mut self, control: u8, target: u8) -> Result<()> {
        let c = self.need_q(control)?;
        let t = self.need_q(target)?;
        if c == t {
            return Err(Error::Runtime {
                message: "E546: cz control and target must differ".into(),
            });
        }
        let cbit = 1usize << c;
        let tbit = 1usize << t;
        for i in 0..self.dim() {
            if (i & cbit != 0) && (i & tbit != 0) {
                self.amps[i] = self.amps[i].scale(-1.0);
            }
        }
        self.tick();
        Ok(())
    }

    fn swap(&mut self, a: u8, b: u8) -> Result<()> {
        let qa = self.need_q(a)?;
        let qb = self.need_q(b)?;
        if qa == qb {
            return Err(Error::Runtime {
                message: "E546: swap qubits must differ".into(),
            });
        }
        let abit = 1usize << qa;
        let bbit = 1usize << qb;
        let mut next = self.amps.clone();
        for i in 0..self.dim() {
            let a_set = i & abit != 0;
            let b_set = i & bbit != 0;
            if a_set != b_set {
                let j = i ^ abit ^ bbit;
                if i < j {
                    next.swap(i, j);
                }
            }
        }
        self.amps = next;
        self.tick();
        Ok(())
    }

    fn toffoli(&mut self, c1: u8, c2: u8, target: u8) -> Result<()> {
        let a = self.need_q(c1)?;
        let b = self.need_q(c2)?;
        let t = self.need_q(target)?;
        if a == b || a == t || b == t {
            return Err(Error::Runtime {
                message: "E546: toffoli/ccx needs three distinct qubits".into(),
            });
        }
        let abit = 1usize << a;
        let bbit = 1usize << b;
        let tbit = 1usize << t;
        let mut next = vec![C::zero(); self.dim()];
        for i in 0..self.dim() {
            let j = if (i & abit != 0) && (i & bbit != 0) {
                i ^ tbit
            } else {
                i
            };
            next[j] = next[j].add(self.amps[i]);
        }
        self.amps = next;
        self.tick();
        Ok(())
    }

    fn measure(&mut self, q: u8) -> Result<i64> {
        if self.break_on_measure {
            return Err(Error::Runtime {
                message: "E547: quantum breakpoint on measure".into(),
            });
        }
        let q = self.need_q(q)?;
        let bit = 1usize << q;
        let mut p1 = 0.0;
        for (i, a) in self.amps.iter().enumerate() {
            if i & bit != 0 {
                p1 += a.norm2();
            }
        }
        // Deterministic, RNG-less: prefer 0 on a fair (or FP-near) 50/50.
        let outcome = if p1 > 0.5 + 1e-12 { 1 } else { 0 };
        let mut next = vec![C::zero(); self.dim()];
        let mut norm = 0.0;
        for (i, a) in self.amps.iter().enumerate() {
            let bit_set = (i & bit) != 0;
            if (outcome == 1) == bit_set {
                next[i] = *a;
                norm += a.norm2();
            }
        }
        let s = if norm > 0.0 { 1.0 / norm.sqrt() } else { 1.0 };
        for a in &mut next {
            *a = a.scale(s);
        }
        self.amps = next;
        self.tick();
        // SPAM / readout: flip *reported* bit when spam_p > 0.5 (state already collapsed).
        let reported = if self.spam_p > 0.5 {
            1 - outcome
        } else {
            outcome
        };
        Ok(reported)
    }

    /// Peephole: cancel adjacent identical self-inverse 1q ops in circ (H/X/Z/CX pairs).
    fn peephole(&mut self) -> usize {
        let cancel = ["h ", "x ", "z ", "cx "];
        let mut out: Vec<String> = Vec::new();
        let mut removed = 0usize;
        for op in self.circ.drain(..) {
            if let Some(prev) = out.last() {
                let pairs = cancel.iter().any(|p| {
                    prev.starts_with(p)
                        && op.starts_with(p)
                        && prev == &op
                        && !prev.starts_with("qreg")
                });
                if pairs {
                    out.pop();
                    removed += 1;
                    continue;
                }
            }
            out.push(op);
        }
        self.circ = out;
        // depth/gate_count stay as executed history; circ is optimized view
        removed
    }

    /// Multi-shot: clone state per shot (original restored). Deterministic → identical bits.
    fn measure_shots(&mut self, q: u8, shots: i64) -> Result<Vec<i64>> {
        if shots < 1 {
            return Err(Error::Runtime {
                message: "E546: measure_shots needs shots >= 1".into(),
            });
        }
        if shots > 10_000 {
            return Err(Error::Runtime {
                message: "E545: measure_shots capped at 10000 (memory/fuel guard)".into(),
            });
        }
        let _ = self.need_q(q)?;
        let snap = self.clone();
        let mut out = Vec::with_capacity(shots as usize);
        for _ in 0..shots {
            *self = snap.clone();
            out.push(self.measure(q)?);
        }
        *self = snap.clone();
        self.gate_count = snap.gate_count + 1;
        self.depth = snap.depth + 1;
        Ok(out)
    }
}

thread_local! {
    static SIM: RefCell<Sim> = RefCell::new(Sim::new());
    static TENANTS: RefCell<std::collections::HashMap<String, Sim>> =
        RefCell::new(std::collections::HashMap::new());
    static TENANT: RefCell<Option<String>> = const { RefCell::new(None) };
}

pub fn reset() {
    SIM.with(|s| *s.borrow_mut() = Sim::new());
}

/// Multi-tenant isolation: stash current world, switch to named sim (or fresh).
pub fn quantum_tenant_enter(name: &str) -> Result<()> {
    meter()?;
    let name = name.trim();
    if name.is_empty() {
        return Err(Error::Runtime {
            message: "E546: tenant name empty".into(),
        });
    }
    TENANT.with(|t| {
        TENANTS.with(|map| {
            SIM.with(|sim| {
                let mut map = map.borrow_mut();
                let mut cur = sim.borrow_mut();
                if let Some(prev) = t.borrow().clone() {
                    map.insert(prev, cur.clone());
                } else {
                    map.insert("_default".into(), cur.clone());
                }
                *cur = map.remove(name).unwrap_or_else(Sim::new);
                *t.borrow_mut() = Some(name.to_string());
            });
        });
    });
    Ok(())
}

pub fn quantum_tenant_leave() -> Result<()> {
    meter()?;
    TENANT.with(|t| {
        TENANTS.with(|map| {
            SIM.with(|sim| {
                let mut map = map.borrow_mut();
                let mut cur = sim.borrow_mut();
                if let Some(prev) = t.borrow_mut().take() {
                    map.insert(prev, cur.clone());
                }
                *cur = map.remove("_default").unwrap_or_else(Sim::new);
            });
        });
    });
    Ok(())
}

/// Explicit Lyn builtin — same as host reset of the quantum world.
pub fn quantum_reset() -> Result<()> {
    meter()?;
    reset();
    Ok(())
}

/// No-op barrier for tooling / IR (inventory). Does not burn quota.
pub fn quantum_barrier() {}

fn handle(q: i64) -> Result<u8> {
    if q < 0 || q > 255 {
        return Err(Error::Runtime {
            message: "E546: bad qubit handle".into(),
        });
    }
    Ok(q as u8)
}

fn angle(v: f64) -> f64 {
    // keep finite; NaN/inf → 0 for safety in dogfood
    if v.is_finite() {
        v
    } else {
        0.0
    }
}

pub fn qalloc() -> Result<i64> {
    meter()?;
    SIM.with(|s| Ok(i64::from(s.borrow_mut().alloc()?)))
}

pub fn h(q: i64) -> Result<()> {
    meter()?;
    let q = handle(q)?;
    SIM.with(|s| s.borrow_mut().h(q))
}

pub fn x(q: i64) -> Result<()> {
    meter()?;
    let q = handle(q)?;
    SIM.with(|s| s.borrow_mut().x(q))
}

pub fn y(q: i64) -> Result<()> {
    meter()?;
    let q = handle(q)?;
    SIM.with(|s| s.borrow_mut().y(q))
}

pub fn z(q: i64) -> Result<()> {
    meter()?;
    let q = handle(q)?;
    SIM.with(|s| s.borrow_mut().z(q))
}

pub fn s(q: i64) -> Result<()> {
    meter()?;
    let q = handle(q)?;
    SIM.with(|s| s.borrow_mut().s(q))
}

pub fn t(q: i64) -> Result<()> {
    meter()?;
    let q = handle(q)?;
    SIM.with(|s| s.borrow_mut().t_gate(q))
}

pub fn rx(q: i64, theta: f64) -> Result<()> {
    meter()?;
    let q = handle(q)?;
    SIM.with(|s| s.borrow_mut().rx(q, angle(theta)))
}

pub fn ry(q: i64, theta: f64) -> Result<()> {
    meter()?;
    let q = handle(q)?;
    SIM.with(|s| s.borrow_mut().ry(q, angle(theta)))
}

pub fn rz(q: i64, theta: f64) -> Result<()> {
    meter()?;
    let q = handle(q)?;
    SIM.with(|s| s.borrow_mut().rz(q, angle(theta)))
}

pub fn cnot(control: i64, target: i64) -> Result<()> {
    meter()?;
    let c = handle(control)?;
    let t = handle(target)?;
    SIM.with(|s| s.borrow_mut().cnot(c, t))
}

pub fn cz(control: i64, target: i64) -> Result<()> {
    meter()?;
    let c = handle(control)?;
    let t = handle(target)?;
    SIM.with(|s| s.borrow_mut().cz(c, t))
}

pub fn swap(a: i64, b: i64) -> Result<()> {
    meter()?;
    let a = handle(a)?;
    let b = handle(b)?;
    SIM.with(|s| s.borrow_mut().swap(a, b))
}

pub fn toffoli(c1: i64, c2: i64, target: i64) -> Result<()> {
    meter()?;
    let c1 = handle(c1)?;
    let c2 = handle(c2)?;
    let t = handle(target)?;
    SIM.with(|s| s.borrow_mut().toffoli(c1, c2, t))
}

pub fn measure(q: i64) -> Result<i64> {
    meter()?;
    let q = handle(q)?;
    SIM.with(|s| s.borrow_mut().measure(q))
}

pub fn measure_shots(q: i64, shots: i64) -> Result<Vec<i64>> {
    meter()?;
    let q = handle(q)?;
    SIM.with(|s| s.borrow_mut().measure_shots(q, shots))
}

pub fn quantum_gate_count() -> i64 {
    SIM.with(|s| s.borrow().gate_count as i64)
}

pub fn quantum_depth() -> i64 {
    SIM.with(|s| s.borrow().depth as i64)
}

/// Ideal sim → 1.0; with noisy_sim → 1 - noise_p (toy error-rate introspect).
pub fn quantum_fidelity() -> f64 {
    SIM.with(|s| {
        let sim = s.borrow();
        if sim.noisy {
            (1.0 - sim.noise_p).clamp(0.0, 1.0)
        } else {
            1.0
        }
    })
}

pub fn qubit_count() -> i64 {
    SIM.with(|s| s.borrow().n as i64)
}

/// Circuit width (= allocated qubits).
pub fn quantum_width() -> i64 {
    qubit_count()
}

pub fn quantum_noisy(on: i64, p: f64) -> Result<()> {
    meter()?;
    SIM.with(|s| {
        let mut sim = s.borrow_mut();
        sim.noisy = on != 0;
        if p.is_finite() && p >= 0.0 {
            sim.noise_p = p.clamp(0.0, 1.0);
        }
    });
    Ok(())
}

pub fn quantum_spam(p: f64) -> Result<()> {
    meter()?;
    SIM.with(|s| {
        s.borrow_mut().spam_p = if p.is_finite() {
            p.clamp(0.0, 1.0)
        } else {
            0.0
        };
    });
    Ok(())
}

pub fn quantum_t1_t2(t1: f64, t2: f64) -> Result<()> {
    meter()?;
    SIM.with(|s| {
        let mut sim = s.borrow_mut();
        if t1.is_finite() && t1 > 0.0 {
            sim.t1 = t1;
        }
        if t2.is_finite() && t2 > 0.0 {
            sim.t2 = t2;
        }
    });
    Ok(())
}

/// Idle damp using T1/T2: amp damp ~ exp(-dt/T1), phase ~ exp(-dt/T2).
pub fn quantum_idle(q: i64, dt: f64) -> Result<()> {
    meter()?;
    let q = handle(q)?;
    let dt = if dt.is_finite() && dt > 0.0 { dt } else { 0.0 };
    SIM.with(|s| {
        let (t1, t2) = {
            let sim = s.borrow();
            (sim.t1, sim.t2)
        };
        let g = (1.0 - (-dt / t1).exp()).clamp(0.0, 1.0);
        let l = (1.0 - (-dt / t2).exp()).clamp(0.0, 1.0);
        let mut sim = s.borrow_mut();
        sim.amplitude_damp(q, g)?;
        sim.phase_damp(q, l)
    })
}

/// ZZ syndrome bit for two data qubits (measure a⊕b via cnot into fresh? toy: measure both XOR).
pub fn syndrome_zz(a: i64, b: i64) -> Result<i64> {
    meter()?;
    let a = handle(a)?;
    let b = handle(b)?;
    SIM.with(|s| {
        let mut sim = s.borrow_mut();
        let _ = sim.need_q(a)?;
        let _ = sim.need_q(b)?;
        // Non-destructive toy: parity of deterministic measure probs without collapse —
        // use cnot then measure target then cnot undo would need copy; instead XOR collapsed:
        let ma = sim.measure(a)?;
        let mb = sim.measure(b)?;
        Ok(ma ^ mb)
    })
}

pub fn quantum_optimize() -> Result<i64> {
    meter()?;
    Ok(SIM.with(|s| s.borrow_mut().peephole() as i64))
}

/// Routing stub: suggest SWAP path JSON between qubits (linear map).
pub fn quantum_route(from: i64, to: i64) -> Result<String> {
    meter()?;
    let a = handle(from)? as i64;
    let b = handle(to)? as i64;
    let n = qubit_count();
    if a >= n || b >= n {
        return Err(Error::Runtime {
            message: "E546: route qubit out of range".into(),
        });
    }
    let mut path = Vec::new();
    let (mut cur, end) = if a < b { (a, b) } else { (b, a) };
    while cur < end {
        path.push(format!("[{cur},{}]", cur + 1));
        cur += 1;
    }
    Ok(format!(
        "{{\"from\":{from},\"to\":{to},\"swaps\":[{}],\"hint\":\"linear topology stub\"}}",
        path.join(",")
    ))
}

/// Set coupling map from JSON-ish pairs string: "0-1,1-2" or empty = all-to-all.
pub fn quantum_coupling(spec: &str) -> Result<()> {
    meter()?;
    let mut edges = Vec::new();
    let spec = spec.trim();
    if !spec.is_empty() {
        for part in spec.split(',') {
            let part = part.trim();
            let (a, b) = if let Some((l, r)) = part.split_once('-') {
                (l.trim(), r.trim())
            } else if let Some((l, r)) = part.split_once(':') {
                (l.trim(), r.trim())
            } else {
                return Err(Error::Runtime {
                    message: "E546: coupling expects pairs like 0-1,1-2".into(),
                });
            };
            let a: u8 = a.parse().map_err(|_| Error::Runtime {
                message: "E546: bad coupling qubit".into(),
            })?;
            let b: u8 = b.parse().map_err(|_| Error::Runtime {
                message: "E546: bad coupling qubit".into(),
            })?;
            let (lo, hi) = if a < b { (a, b) } else { (b, a) };
            if lo != hi {
                edges.push((lo, hi));
            }
        }
    }
    SIM.with(|s| s.borrow_mut().coupling = edges);
    Ok(())
}

pub fn quantum_coupling_json() -> String {
    SIM.with(|s| {
        let sim = s.borrow();
        if sim.coupling.is_empty() {
            return "{\"topology\":\"all-to-all\",\"edges\":[]}".into();
        }
        let e: Vec<String> = sim
            .coupling
            .iter()
            .map(|(a, b)| format!("[{a},{b}]"))
            .collect();
        format!(
            "{{\"topology\":\"custom\",\"edges\":[{}]}}",
            e.join(",")
        )
    })
}

/// Cost / fuel estimate JSON for current circ.
pub fn quantum_cost() -> String {
    let gc = quantum_gate_count();
    let depth = quantum_depth();
    let width = quantum_width();
    let fuel = gc + depth; // toy
    format!(
        "{{\"backend\":\"sim\",\"gates\":{gc},\"depth\":{depth},\"width\":{width},\"fuel_est\":{fuel}}}"
    )
}

/// Snapshot job result for offline replay.
pub fn quantum_job_save(id: &str) -> String {
    let dump = dump_json();
    let job = format!(
        "{{\"k\":\"quantum.job\",\"id\":{},\"status\":\"done\",\"result\":{}}}",
        serde_json_str(id),
        dump
    );
    SIM.with(|s| s.borrow_mut().last_job = job.clone());
    job
}

pub fn quantum_job_status(id: &str) -> String {
    SIM.with(|s| {
        let sim = s.borrow();
        if sim.last_job.contains(id) && !sim.last_job.is_empty() {
            format!(
                "{{\"k\":\"quantum.job.status\",\"id\":{},\"status\":\"done\",\"replay\":true}}",
                serde_json_str(id)
            )
        } else if sim.last_job.is_empty() {
            format!(
                "{{\"k\":\"quantum.job.status\",\"id\":{},\"status\":\"unknown\"}}",
                serde_json_str(id)
            )
        } else {
            format!(
                "{{\"k\":\"quantum.job.status\",\"id\":{},\"status\":\"done\",\"note\":\"last job differs\"}}",
                serde_json_str(id)
            )
        }
    })
}

pub fn quantum_job_replay() -> Result<String> {
    SIM.with(|s| {
        let job = s.borrow().last_job.clone();
        if job.is_empty() {
            Err(Error::Runtime {
                message: "E546: no job to replay".into(),
            })
        } else {
            Ok(job)
        }
    })
}

fn serde_json_str(s: &str) -> String {
    format!("\"{}\"", s.replace('\\', "\\\\").replace('\"', "\\\""))
}

/// Env/backends doctor report.
pub fn doctor_json() -> String {
    let max = configured_max_qubits();
    let large = allow_large();
    format!(
        "{{\"ok\":true,\"backend\":\"sim\",\"max_qubits\":{max},\"allow_large\":{large},\"kits\":[\"qpu_submit\",\"vendor_sim\",\"ibm_quantum\",\"aws_braket\",\"azure_quantum\",\"vqe_qaoa\",\"aer_sim\",\"photonic_kit\",\"annealer_kit\"],\"noise\":[\"depolarize\",\"amplitude_damp\",\"phase_damp\",\"spam\",\"t1t2\",\"zne\",\"pec\",\"dd\"],\"native\":\"eval-bridge\",\"qpu_hardware\":false}}"
    )
}

/// REPL / helper cheatsheet JSON for `lyn quantum helpers`.
pub fn helpers_json() -> String {
    r#"{"repl":["quantum_reset()","q:=qalloc()","h(q)","cx(a,b)","measure(q)","quantum_dump()","lyn quantum status|doctor|helpers"],"notes":"TLS heap sim; effect /quantum required"}"#
        .into()
}

/// Parallel schedule hint: greedy pack non-overlapping ops into layers.
pub fn quantum_schedule() -> String {
    SIM.with(|s| {
        let sim = s.borrow();
        let mut layers: Vec<Vec<u8>> = Vec::new();
        for op in &sim.circ {
            if op.starts_with("qreg") {
                continue;
            }
            let qs = parse_qubits_in_op(op);
            if qs.is_empty() {
                layers.push(Vec::new());
                continue;
            }
            let mut placed = false;
            for layer in &mut layers {
                if qs.iter().all(|q| !layer.contains(q)) {
                    layer.extend(qs.iter().copied());
                    placed = true;
                    break;
                }
            }
            if !placed {
                layers.push(qs);
            }
        }
        let parallel = layers.len() as i64;
        format!(
            "{{\"sequential_depth\":{},\"parallel_layers_est\":{},\"hint\":\"greedy non-overlap packing\"}}",
            sim.depth, parallel
        )
    })
}

fn parse_qubits_in_op(op: &str) -> Vec<u8> {
    let mut out = Vec::new();
    let mut rest = op;
    while let Some(i) = rest.find("q[") {
        rest = &rest[i + 2..];
        if let Some(end) = rest.find(']') {
            if let Ok(q) = rest[..end].parse::<u8>() {
                out.push(q);
            }
            rest = &rest[end + 1..];
        } else {
            break;
        }
    }
    out
}

/// Commutation peephole: swap adjacent commuting 1q on different qubits (bubble sort pass).
pub fn quantum_commute_optimize() -> Result<i64> {
    meter()?;
    Ok(SIM.with(|s| {
        let mut sim = s.borrow_mut();
        let mut swaps = 0i64;
        let n = sim.circ.len();
        if n < 2 {
            return 0;
        }
        for i in 0..n.saturating_sub(1) {
            let a = sim.circ[i].clone();
            let b = sim.circ[i + 1].clone();
            if a.starts_with("qreg") || b.starts_with("qreg") {
                continue;
            }
            let qa = parse_qubits_in_op(&a);
            let qb = parse_qubits_in_op(&b);
            let disjoint = !qa.is_empty()
                && !qb.is_empty()
                && qa.iter().all(|x| !qb.contains(x));
            let both_1q = qa.len() == 1 && qb.len() == 1;
            // Prefer moving single-qubit gates earlier past disjoint neighbors
            if disjoint && both_1q && b < a {
                sim.circ.swap(i, i + 1);
                swaps += 1;
            }
        }
        swaps
    }))
}

/// Basis translation stub: describe cx+u3 native set mapping.
pub fn quantum_basis_native() -> String {
    r#"{"native_set":["u3","cx"],"map":{"h":"u3(pi/2,0,pi)","x":"u3(pi,0,pi)","y":"u3(pi,pi/2,pi/2)","z":"u3(0,0,pi)","s":"u3(0,0,pi/2)","t":"u3(0,0,pi/4)","cx":"cx"},"note":"inventory #77 stub — emit via quantum_qasm + rewrite later"}"#
        .into()
}

pub fn quantum_break_measure(on: i64) -> Result<()> {
    meter()?;
    SIM.with(|s| s.borrow_mut().break_on_measure = on != 0);
    Ok(())
}

/// Soft reset one qubit to |0⟩ (measure + conditional X) — mid-circuit deepen.
pub fn quantum_reset_qubit(q: i64) -> Result<()> {
    meter()?;
    let q = handle(q)?;
    SIM.with(|s| {
        let mut sim = s.borrow_mut();
        let prev = sim.break_on_measure;
        sim.break_on_measure = false;
        let bit = sim.measure(q);
        sim.break_on_measure = prev;
        let bit = bit?;
        if bit == 1 {
            sim.x(q)?;
        }
        sim.record(format!("reset q[{q}]"));
        Ok(())
    })
}

/// Surface-code interface sketch (no decoder).
pub fn surface_code_stub(distance: i64) -> String {
    let d = distance.max(3);
    format!(
        "{{\"kind\":\"surface_code\",\"distance\":{d},\"data_qubits\":{},\"ancilla_est\":{},\"decoder\":\"none\",\"note\":\"interface only — no full decode\"}}",
        d * d,
        d * d - 1
    )
}

/// Shor [[9,1,3]] sketch metadata (run under raised cap).
pub fn shor9_stub() -> String {
    r#"{"kind":"shor9","n_qubits":9,"code":"[[9,1,3]]","needs":"LYN_QUANTUM_MAX_QUBITS=16","note":"educational sketch — see corpus/quantum_shor9.lyn"}"#
        .into()
}

/// Export Circ as Qiskit-shaped QuantumCircuit JSON (not a live Qiskit object).
pub fn quantum_qiskit_json() -> String {
    SIM.with(|s| {
        let sim = s.borrow();
        let mut gates = Vec::new();
        for op in &sim.circ {
            if op.starts_with("qreg") {
                continue;
            }
            gates.push(format!("{{\"name\":{},\"raw\":{}}}", serde_json_str(op), serde_json_str(op)));
        }
        format!(
            "{{\"schema\":\"qiskit.circuit.stub\",\"num_qubits\":{},\"gates\":[{}],\"note\":\"JSON export — load via py_call/Qiskit separately\"}}",
            sim.n,
            gates.join(",")
        )
    })
}

/// SVG amplitude bar chart (educational visualizer).
pub fn quantum_svg() -> String {
    SIM.with(|s| {
        let sim = s.borrow();
        let mut bars = String::new();
        let w = 24;
        let h = 80;
        for (i, a) in sim.amps.iter().enumerate() {
            let p = a.norm2().clamp(0.0, 1.0);
            let bh = ((p * (h as f64)) as i64).max(1);
            let x = 10 + i as i64 * (w + 4);
            let y = 10 + h - bh;
            bars.push_str(&format!(
                "<rect x=\"{x}\" y=\"{y}\" width=\"{w}\" height=\"{bh}\" fill=\"#3b82f6\"/>"
            ));
        }
        let width = 20 + sim.amps.len() as i64 * (w + 4);
        format!(
            "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"{width}\" height=\"{}\"><text x=\"8\" y=\"12\" font-size=\"10\">amps n={}</text>{bars}</svg>",
            h + 24,
            sim.n
        )
    })
}

/// Entanglement distribution / quantum networking API sketch (no real link layer).
pub fn quantum_network_stub(nodes: i64) -> String {
    let n = nodes.max(2);
    format!(
        "{{\"kind\":\"quantum_network\",\"nodes\":{n},\"links\":{},\"protocol\":\"epr_distribute\",\"note\":\"API sketch — no photonic hardware\"}}",
        n - 1
    )
}

/// Pulse / waveform control interface metadata (not hardware DAC).
pub fn quantum_pulse(spec: &str) -> String {
    format!(
        "{{\"kind\":\"pulse\",\"spec_len\":{},\"channels\":[\"drive\",\"measure\"],\"note\":\"waveform interface only — deepen via vendor kit\"}}",
        spec.len()
    )
}

/// Zero-noise extrapolation scale schedule (mitigation sketch).
pub fn quantum_zne(scale: f64) -> String {
    let s = if scale.is_finite() && scale >= 1.0 {
        scale
    } else {
        1.0
    };
    format!(
        "{{\"kind\":\"zne\",\"scales\":[1.0,{s},{}],\"fit\":\"linear\",\"note\":\"extrapolation schedule stub — not a calibrated mitigator\"}}",
        s * 2.0
    )
}

/// Probabilistic error cancellation interface sketch.
pub fn quantum_pec(overhead: f64) -> String {
    let o = if overhead.is_finite() && overhead > 0.0 {
        overhead
    } else {
        1.0
    };
    format!(
        "{{\"kind\":\"pec\",\"sampling_overhead\":{o},\"quasi_prob\":true,\"note\":\"interface only — no full noise inversion\"}}"
    )
}

/// Dynamical decoupling sequence helper (XY4-shaped metadata).
pub fn quantum_dd(cycles: i64) -> String {
    let c = cycles.max(1);
    format!(
        "{{\"kind\":\"dynamical_decoupling\",\"seq\":\"XY4\",\"cycles\":{c},\"pulses\":{},\"note\":\"idle-protection sketch\"}}",
        c * 4
    )
}

/// Quantum volume / CLOPS-style benchmark pack metadata.
pub fn quantum_volume(width: i64) -> String {
    let w = width.clamp(2, 8);
    format!(
        "{{\"kind\":\"quantum_volume\",\"width\":{w},\"depth\":{w},\"qv_est\":{},\"clops\":\"n/a\",\"note\":\"educational pack — not a calibrated QV run\"}}",
        1i64 << w
    )
}

/// Randomized benchmarking smoke (Clifford count only).
pub fn quantum_rb(n_cliffords: i64) -> String {
    let n = n_cliffords.clamp(1, 64);
    format!(
        "{{\"kind\":\"randomized_benchmarking\",\"n_cliffords\":{n},\"fidelity_est\":null,\"note\":\"RB smoke stub — deepen with tableau later\"}}"
    )
}

/// Tiny process tomography stub (χ matrix shape only).
pub fn process_tomography_stub(qubits: i64) -> String {
    let q = qubits.clamp(1, 2);
    let dim = 1i64 << (2 * q);
    format!(
        "{{\"kind\":\"process_tomography\",\"qubits\":{q},\"chi_dim\":{dim},\"note\":\"shape only — no full χ reconstruction\"}}"
    )
}

/// Inventory stub table: (builtin name, kind tag, tainted).
/// Closes a dense Phase A slice without claiming full HW/algorithms.
pub const INVENTORY_STUBS: &[(&str, &str, bool)] = &[
    ("decoder_kit", "decoder", true),
    ("cirq_cloud", "cirq_cloud", true),
    ("ionq_rigetti", "ionq_rigetti", true),
    ("tui_bloch_amp", "tui_bloch", false),
    ("quantum_bench_wall", "bench_wall", false),
    ("state_tomography_stub", "state_tomography", false),
    ("hamiltonian_pauli", "hamiltonian", false),
    ("trotterize", "trotter", false),
    ("ansatz_hardware", "ansatz", false),
    ("param_shift_kit", "param_shift", true),
    ("pennylane_kit", "pennylane", true),
    ("qutip_kit", "qutip", true),
    ("openfermion_kit", "openfermion", true),
    ("gpu_sv_backend", "gpu_sv", false),
    ("mps_backend", "mps", false),
    ("distributed_sim", "distributed_sim", false),
    ("clifford_t_cost", "clifford_t", false),
    ("magic_state_iface", "magic_state", false),
    ("lattice_surgery", "lattice_surgery", false),
    ("zx_rewrite_kit", "zx", true),
    ("circuit_diff", "circuit_diff", false),
    ("resource_estimator", "resource_estimator", true),
    ("classical_callback", "classical_callback", false),
    ("job_priority", "job_priority", false),
    ("calibration_schema", "calibration", false),
    ("drift_detect", "drift", false),
    ("qml_hybrid_kit", "qml_hybrid", true),
    ("quil_cirq_import", "quil_cirq_import", false),
    ("edu_notebook_pack", "edu_notebook", false),
    ("f_qu_finalize", "f_qu_finalize", false),
    ("repeater_stub", "repeater", false),
    ("blind_qc_stub", "blind_qc", false),
    ("qmemory_buffer", "qmemory", false),
    ("cv_gaussian_stub", "cv_gaussian", false),
    ("boson_sampling_stub", "boson_sampling", false),
    ("neutral_atom_kit", "neutral_atom", true),
    ("spin_qubit_profile", "spin_qubit", false),
    ("cryo_control_meta", "cryo_control", false),
    ("crosstalk_model", "crosstalk", false),
    ("leakage_model", "leakage", false),
    ("mbqc_sketch", "mbqc", false),
    ("cluster_state", "cluster_state", false),
    ("shannon_demo", "shannon", false),
    ("distill_protocol", "distill", false),
    ("teleport_intent", "teleport_intent", false),
    ("superdense_demo", "superdense", false),
    ("fingerprint_toy", "fingerprint", false),
    ("hhl_toy", "hhl", false),
    ("qwalk_demo", "qwalk", false),
    // close50b — remaining Phase A batch4
    ("adiabatic_schedule", "adiabatic", false),
    ("qaoa_maxcut_kit", "qaoa_maxcut", true),
    ("vqe_h2_kit", "vqe_h2", true),
    ("active_space_helper", "active_space", false),
    ("excited_state_kit", "excited_state", true),
    ("grape_control_kit", "grape", true),
    ("compile_ion_native", "compile_ion", false),
    ("compile_supercond_native", "compile_supercond", false),
    ("layout_schedule", "layout_schedule", false),
    ("sabre_route", "sabre", false),
    ("circuit_cutting", "circuit_cutting", false),
    ("wire_cutting", "wire_cutting", false),
    ("shadow_tomo_kit", "shadow_tomo", true),
    ("classical_shadows", "classical_shadows", false),
    ("qasm_dataset_pack", "qasm_dataset", false),
    ("quantum_ci_matrix", "ci_matrix", false),
    ("qasm_fuzz_pack", "qasm_fuzz", false),
    ("amp_dump_caps", "amp_dump_caps", false),
    ("quantum_operators_doc", "quantum_operators_doc", false),
];

/// Phase B PQC kit stubs (TAINTED until verify_gate).
pub const PQC_STUBS: &[(&str, &str)] = &[
    ("pqc_kem_encaps", "pqc_kem_encaps"),
    ("pqc_kem_decaps", "pqc_kem_decaps"),
    ("pqc_sign", "pqc_sign"),
    ("pqc_verify", "pqc_verify"),
    ("pqc_hybrid_encaps", "pqc_hybrid"),
    ("pqc_keygen", "pqc_keygen"),
    ("pqc_rotate", "pqc_rotate"),
    ("pqc_revoke", "pqc_revoke"),
    ("pqc_kem_blob", "pqc_kem_blob"),
    ("pqc_negotiate", "pqc_negotiate"),
    ("pqc_backup_export", "pqc_backup"),
    ("pqc_hsm_kit", "pqc_hsm"),
    ("pqc_cert_chain", "pqc_cert"),
    ("pqc_hybrid_tls_demo", "pqc_hybrid_tls"),
    ("measure_entropy", "measure_entropy"),
    ("pqc_age_kit", "pqc_age"),
    ("pqc_key_ceremony", "pqc_ceremony"),
    ("pqc_crypto_bom", "pqc_bom"),
];

/// Teaching / later quantum sketches (not product bar).
pub const QUANTUM_LATER_STUBS: &[(&str, &str)] = &[
    ("feedforward_stub", "feedforward"),
    ("density_matrix_stub", "density_matrix"),
    ("stabilizer_tableau_stub", "stabilizer"),
    ("qml_kit_door", "qml_kit"),
    ("bb84_qkd_demo", "bb84"),
    ("quantum_money_demo", "qmoney"),
    ("solovay_kitaev_stub", "solovay_kitaev"),
    ("ftqc_nongoal", "ftqc_nongoal"),
    ("silicon_compiler_nongoal", "silicon_nongoal"),
    ("logical_os_nongoal", "logical_os_nongoal"),
    ("onchip_runtime_nongoal", "onchip_nongoal"),
];

pub fn inventory_stub(kind: &str) -> String {
    format!(
        "{{\"kind\":{kind:?},\"ok\":true,\"note\":\"inventory stub — interface/demo only; deepen via kits/py_call\"}}"
    )
}

/// Wall-clock smoke for tiny Bell circuit (n=2).
pub fn quantum_bench_wall() -> String {
    use std::time::Instant;
    let t0 = Instant::now();
    let _ = (|| -> Result<()> {
        reset();
        let a = qalloc()?;
        let b = qalloc()?;
        h(a)?;
        cnot(a, b)?;
        let _ = measure(a)?;
        let _ = measure(b)?;
        Ok(())
    })();
    let ms = t0.elapsed().as_secs_f64() * 1000.0;
    format!(
        "{{\"kind\":\"bench_wall\",\"n\":2,\"circuit\":\"bell\",\"wall_ms\":{ms:.3},\"note\":\"CPU SV smoke — not a QV run\"}}"
    )
}

pub fn depolarize(q: i64, p: f64) -> Result<()> {
    meter()?;
    let q = handle(q)?;
    SIM.with(|s| s.borrow_mut().depolarize(q, p))
}

pub fn amplitude_damp(q: i64, gamma: f64) -> Result<()> {
    meter()?;
    let q = handle(q)?;
    SIM.with(|s| s.borrow_mut().amplitude_damp(q, gamma))
}

pub fn phase_damp(q: i64, lambda: f64) -> Result<()> {
    meter()?;
    let q = handle(q)?;
    SIM.with(|s| s.borrow_mut().phase_damp(q, lambda))
}

/// Gate-list Circ JSON (inventory circuit value).
pub fn circ_json() -> String {
    SIM.with(|s| {
        let sim = s.borrow();
        let ops: Vec<String> = sim
            .circ
            .iter()
            .map(|o| format!("\"{}\"", o.replace('\"', "\\\"")))
            .collect();
        format!(
            "{{\"kind\":\"Circ\",\"n\":{},\"depth\":{},\"width\":{},\"ops\":[{}]}}",
            sim.n,
            sim.depth,
            sim.n,
            ops.join(",")
        )
    })
}

/// OpenQASM 2.0 emit from recorded Circ.
pub fn qasm_emit() -> String {
    SIM.with(|s| {
        let sim = s.borrow();
        let mut out = String::from("OPENQASM 2.0;\ninclude \"qelib1.inc\";\n");
        out.push_str(&format!("qreg q[{}];\n", sim.n.max(1)));
        for op in &sim.circ {
            if op.starts_with("qreg[") {
                continue;
            }
            if op.contains("amplitude_damp")
                || op.contains("phase_damp")
                || op.contains("depolarize")
            {
                out.push_str(&format!("// {op}\n"));
                continue;
            }
            // ops already qasm-ish: `h q[0]` / `cx q[0],q[1]` / `rx(θ) q[0]`
            out.push_str(op);
            out.push_str(";\n");
        }
        out
    })
}

/// Minimal OpenQASM ingest: lines `h q[i];` `x q[i];` `cx q[a],q[b];` after ensuring qubits.
pub fn qasm_ingest(src: &str) -> Result<()> {
    meter()?;
    SIM.with(|s| {
        let mut sim = s.borrow_mut();
        for raw in src.lines() {
            let line = raw.split("//").next().unwrap_or("").trim();
            if line.is_empty()
                || line.starts_with("OPENQASM")
                || line.starts_with("include")
                || line.starts_with("qreg")
                || line.starts_with("creg")
            {
                continue;
            }
            let line = line.trim_end_matches(';').trim();
            if let Some(rest) = line.strip_prefix("h q[") {
                let q: u8 = rest
                    .trim_end_matches(']')
                    .parse()
                    .map_err(|_| Error::Runtime {
                        message: "E546: qasm_ingest bad h".into(),
                    })?;
                while sim.n <= q as usize {
                    sim.alloc()?;
                }
                sim.h(q)?;
            } else if let Some(rest) = line.strip_prefix("x q[") {
                let q: u8 = rest
                    .trim_end_matches(']')
                    .parse()
                    .map_err(|_| Error::Runtime {
                        message: "E546: qasm_ingest bad x".into(),
                    })?;
                while sim.n <= q as usize {
                    sim.alloc()?;
                }
                sim.x(q)?;
            } else if let Some(rest) = line.strip_prefix("cx q[") {
                // cx q[0],q[1]
                let parts: Vec<&str> = rest.split(",q[").collect();
                if parts.len() != 2 {
                    return Err(Error::Runtime {
                        message: "E546: qasm_ingest bad cx".into(),
                    });
                }
                let c: u8 = parts[0]
                    .trim_end_matches(']')
                    .parse()
                    .map_err(|_| Error::Runtime {
                        message: "E546: qasm_ingest bad cx ctrl".into(),
                    })?;
                let t: u8 = parts[1]
                    .trim_end_matches(']')
                    .parse()
                    .map_err(|_| Error::Runtime {
                        message: "E546: qasm_ingest bad cx tgt".into(),
                    })?;
                while sim.n <= c.max(t) as usize {
                    sim.alloc()?;
                }
                sim.cnot(c, t)?;
            } else {
                return Err(Error::Runtime {
                    message: format!("E546: qasm_ingest unsupported `{line}`"),
                });
            }
        }
        Ok(())
    })
}

/// Status JSON for `lyn quantum` (backend honesty).
pub fn status_json() -> String {
    let n = qubit_count();
    let gc = quantum_gate_count();
    let depth = quantum_depth();
    let max = configured_max_qubits();
    let fid = quantum_fidelity();
    let noisy = SIM.with(|s| s.borrow().noisy);
    format!(
        "{{\"backend\":\"{}\",\"qubits\":{n},\"max_qubits\":{max},\"gate_count\":{gc},\"depth\":{depth},\"width\":{n},\"fidelity\":{fid},\"noisy\":{noisy},\"native\":\"eval-bridge for extended quantum gates\",\"qpu\":\"stub-kit TAINTED\"}}",
        if noisy { "noisy_sim" } else { "sim" }
    )
}

/// Amplitude dump JSON (re/im per basis index).
pub fn dump_json() -> String {
    let max = std::env::var("LYN_QUANTUM_DUMP_MAX")
        .ok()
        .and_then(|s| s.parse::<usize>().ok())
        .unwrap_or(64)
        .max(1);
    SIM.with(|s| {
        let sim = s.borrow();
        let total = sim.amps.len();
        let take = total.min(max);
        let mut parts = Vec::with_capacity(take);
        for (i, a) in sim.amps.iter().take(take).enumerate() {
            parts.push(format!(
                "{{\"i\":{i},\"re\":{:.10},\"im\":{:.10},\"p\":{:.10}}}",
                a.re,
                a.im,
                a.norm2()
            ));
        }
        format!(
            "{{\"n\":{},\"amps_total\":{},\"amps_emitted\":{},\"truncated\":{},\"dump_max\":{},\"amps\":[{}]}}",
            sim.n,
            total,
            take,
            total > take,
            max,
            parts.join(",")
        )
    })
}

/// Bloch vector for one qubit (reduced DM). Ideal single-qubit or partial trace.
pub fn bloch_json(q: i64) -> Result<String> {
    let q = handle(q)? as usize;
    SIM.with(|s| {
        let sim = s.borrow();
        if q >= sim.n {
            return Err(Error::Runtime {
                message: format!("E546: bad qubit id {q} (allocated 0..{})", sim.n),
            });
        }
        let bit = 1usize << q;
        let mut rho00 = 0.0;
        let mut rho11 = 0.0;
        let mut rho01_re = 0.0;
        let mut rho01_im = 0.0;
        for i in 0..sim.dim() {
            if i & bit != 0 {
                continue;
            }
            let j = i | bit;
            let a0 = sim.amps[i];
            let a1 = sim.amps[j];
            rho00 += a0.norm2();
            rho11 += a1.norm2();
            // ρ01 += a0 * conj(a1)
            rho01_re += a0.re * a1.re + a0.im * a1.im;
            rho01_im += a0.im * a1.re - a0.re * a1.im;
        }
        let x = 2.0 * rho01_re;
        let y = 2.0 * rho01_im;
        let z = rho00 - rho11;
        Ok(format!(
            "{{\"q\":{q},\"x\":{x:.8},\"y\":{y:.8},\"z\":{z:.8},\"backend\":\"sim\"}}"
        ))
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn bell_xx_after_h_cnot() {
        reset();
        let a = qalloc().unwrap();
        let b = qalloc().unwrap();
        h(a).unwrap();
        cnot(a, b).unwrap();
        assert_eq!(measure(a).unwrap(), 0);
        assert_eq!(measure(b).unwrap(), 0);
    }

    #[test]
    fn cap_e545() {
        reset();
        assert!(qalloc().is_ok());
        assert!(qalloc().is_ok());
        assert!(qalloc().is_ok());
        let e = qalloc().unwrap_err().to_string();
        assert!(e.contains("E545"), "{e}");
    }

    #[test]
    fn z_phase_on_one() {
        reset();
        let q = qalloc().unwrap();
        x(q).unwrap();
        z(q).unwrap();
        assert_eq!(measure(q).unwrap(), 1);
    }

    #[test]
    fn cnot_same_qubit_e546() {
        reset();
        let q = qalloc().unwrap();
        let e = cnot(q, q).unwrap_err().to_string();
        assert!(e.contains("E546"), "{e}");
    }

    #[test]
    fn cap_e545_diagnostic_code() {
        reset();
        assert!(qalloc().is_ok());
        assert!(qalloc().is_ok());
        assert!(qalloc().is_ok());
        let e = qalloc().unwrap_err().to_diagnostic().code;
        assert_eq!(e, "E545");
    }

    #[test]
    fn rx_pi_equals_x() {
        reset();
        let q = qalloc().unwrap();
        rx(q, std::f64::consts::PI).unwrap();
        assert_eq!(measure(q).unwrap(), 1);
    }

    #[test]
    fn swap_moves_one() {
        reset();
        let a = qalloc().unwrap();
        let b = qalloc().unwrap();
        x(a).unwrap();
        swap(a, b).unwrap();
        assert_eq!(measure(a).unwrap(), 0);
        assert_eq!(measure(b).unwrap(), 1);
    }

    #[test]
    fn toffoli_flips_on_11() {
        reset();
        let c1 = qalloc().unwrap();
        let c2 = qalloc().unwrap();
        let t = qalloc().unwrap();
        x(c1).unwrap();
        x(c2).unwrap();
        toffoli(c1, c2, t).unwrap();
        assert_eq!(measure(t).unwrap(), 1);
    }

    #[test]
    fn measure_shots_deterministic() {
        reset();
        let q = qalloc().unwrap();
        x(q).unwrap();
        let shots = measure_shots(q, 5).unwrap();
        assert_eq!(shots, vec![1, 1, 1, 1, 1]);
        // original uncollapsed
        assert_eq!(measure(q).unwrap(), 1);
    }

    #[test]
    fn gate_count_ticks() {
        reset();
        assert_eq!(quantum_gate_count(), 0);
        let q = qalloc().unwrap();
        h(q).unwrap();
        assert!(quantum_gate_count() >= 2);
        assert_eq!(quantum_depth(), quantum_gate_count());
    }

    #[test]
    fn qasm_roundtrip_bell() {
        reset();
        qasm_ingest("h q[0];\ncx q[0],q[1];\n").unwrap();
        assert_eq!(measure(0).unwrap(), 0);
        assert_eq!(measure(1).unwrap(), 0);
        let qasm = qasm_emit();
        assert!(qasm.contains("OPENQASM"));
        assert!(circ_json().contains("Circ"));
    }

    #[test]
    fn noise_channels_run() {
        reset();
        let q = qalloc().unwrap();
        x(q).unwrap();
        depolarize(q, 0.1).unwrap();
        amplitude_damp(q, 0.1).unwrap();
        phase_damp(q, 0.1).unwrap();
        quantum_noisy(1, 0.05).unwrap();
        assert!(quantum_fidelity() < 1.0);
        quantum_noisy(0, 0.0).unwrap();
    }

    #[test]
    fn property_xx_hh_identity() {
        reset();
        let q = qalloc().unwrap();
        x(q).unwrap();
        x(q).unwrap();
        assert_eq!(measure(q).unwrap(), 0);
        reset();
        let q = qalloc().unwrap();
        h(q).unwrap();
        h(q).unwrap();
        assert_eq!(measure(q).unwrap(), 0);
    }

    #[test]
    fn tenant_isolation() {
        reset();
        let q = qalloc().unwrap();
        x(q).unwrap();
        quantum_tenant_enter("A").unwrap();
        assert_eq!(qubit_count(), 0);
        let _ = qalloc().unwrap();
        quantum_tenant_enter("B").unwrap();
        assert_eq!(qubit_count(), 0);
        quantum_tenant_leave().unwrap();
    }

    #[test]
    fn batch3b_mitigation_benchmark_stubs() {
        assert!(quantum_network_stub(3).contains("quantum_network"));
        assert!(quantum_pulse("{}").contains("pulse"));
        assert!(quantum_zne(2.0).contains("zne"));
        assert!(quantum_pec(4.0).contains("pec"));
        assert!(quantum_dd(2).contains("XY4"));
        assert!(quantum_volume(3).contains("quantum_volume"));
        assert!(quantum_rb(8).contains("randomized_benchmarking"));
        assert!(process_tomography_stub(1).contains("process_tomography"));
    }

    #[test]
    fn inventory_stub_table_nonempty() {
        assert!(INVENTORY_STUBS.len() >= 49);
        assert!(!PQC_STUBS.is_empty());
        assert!(inventory_stub("hamiltonian").contains("hamiltonian"));
        assert!(quantum_bench_wall().contains("wall_ms"));
        let d = dump_json();
        assert!(d.contains("dump_max"));
    }
}
