//! Tiny CPU state-vector simulator. Backend for effect `quantum`.
//!
//! Default cap = 3 qubits. Policy ladder via `LYN_QUANTUM_MAX_QUBITS` ∈ {3,8,16,24}.
//! Amps grow as 2^n; raising past 16 needs `LYN_QUANTUM_ALLOW_LARGE=1` (memory guard).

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

struct Sim {
    n: usize,
    amps: Vec<C>,
}

impl Sim {
    fn new() -> Self {
        Self {
            n: 0,
            amps: vec![C::one()],
        }
    }

    fn dim(&self) -> usize {
        1usize << self.n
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
        // |ψ⟩ ⊗ |0⟩
        let mut next = vec![C::zero(); self.dim() * 2];
        for (i, a) in self.amps.iter().enumerate() {
            next[i] = *a;
        }
        self.amps = next;
        self.n += 1;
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
        self.gate1(q, |a0, a1| {
            (
                a0.scale(FRAC_1_SQRT_2).add(a1.scale(FRAC_1_SQRT_2)),
                a0.scale(FRAC_1_SQRT_2).add(a1.scale(-FRAC_1_SQRT_2)),
            )
        })
    }

    fn x(&mut self, q: u8) -> Result<()> {
        self.gate1(q, |a0, a1| (a1, a0))
    }

    fn y(&mut self, q: u8) -> Result<()> {
        // Y = [[0,-i],[i,0]]
        self.gate1(q, |a0, a1| {
            let ni = C { re: 0.0, im: -1.0 };
            let i = C::i();
            (a1.mul(ni), a0.mul(i))
        })
    }

    fn z(&mut self, q: u8) -> Result<()> {
        self.gate1(q, |a0, a1| (a0, a1.scale(-1.0)))
    }

    fn s(&mut self, q: u8) -> Result<()> {
        // S = diag(1, i)
        self.gate1(q, |a0, a1| (a0, a1.mul(C::i())))
    }

    fn t_gate(&mut self, q: u8) -> Result<()> {
        // T = diag(1, e^{iπ/4})
        let phase = C {
            re: FRAC_PI_4.cos(),
            im: FRAC_PI_4.sin(),
        };
        self.gate1(q, |a0, a1| (a0, a1.mul(phase)))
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
        Ok(())
    }

    fn cnot(&mut self, control: u8, target: u8) -> Result<()> {
        let c = self.need_q(control)?;
        let t = self.need_q(target)?;
        if c == t {
            return Err(Error::Runtime {
                message: "E546: cnot control and target must differ".into(),
            });
        }
        let cbit = 1usize << c;
        let tbit = 1usize << t;
        let mut next = vec![C::zero(); self.dim()];
        for i in 0..self.dim() {
            let j = if i & cbit != 0 { i ^ tbit } else { i };
            next[j] = next[j].add(self.amps[i]);
        }
        self.amps = next;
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
        Ok(())
    }

    fn measure(&mut self, q: u8) -> Result<i64> {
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
        Ok(outcome)
    }
}

thread_local! {
    static SIM: RefCell<Sim> = RefCell::new(Sim::new());
}

pub fn reset() {
    SIM.with(|s| *s.borrow_mut() = Sim::new());
}

/// Explicit Lyn builtin — same as host reset of the quantum world.
pub fn quantum_reset() {
    reset();
}

/// No-op barrier for tooling / IR (inventory).
pub fn quantum_barrier() {}

fn handle(q: i64) -> Result<u8> {
    if q < 0 || q > 255 {
        return Err(Error::Runtime {
            message: "E546: bad qubit handle".into(),
        });
    }
    Ok(q as u8)
}

pub fn qalloc() -> Result<i64> {
    SIM.with(|s| Ok(i64::from(s.borrow_mut().alloc()?)))
}

pub fn h(q: i64) -> Result<()> {
    let q = handle(q)?;
    SIM.with(|s| s.borrow_mut().h(q))
}

pub fn x(q: i64) -> Result<()> {
    let q = handle(q)?;
    SIM.with(|s| s.borrow_mut().x(q))
}

pub fn y(q: i64) -> Result<()> {
    let q = handle(q)?;
    SIM.with(|s| s.borrow_mut().y(q))
}

pub fn z(q: i64) -> Result<()> {
    let q = handle(q)?;
    SIM.with(|s| s.borrow_mut().z(q))
}

pub fn s(q: i64) -> Result<()> {
    let q = handle(q)?;
    SIM.with(|s| s.borrow_mut().s(q))
}

pub fn t(q: i64) -> Result<()> {
    let q = handle(q)?;
    SIM.with(|s| s.borrow_mut().t_gate(q))
}

pub fn cnot(control: i64, target: i64) -> Result<()> {
    let c = handle(control)?;
    let t = handle(target)?;
    SIM.with(|s| s.borrow_mut().cnot(c, t))
}

pub fn cz(control: i64, target: i64) -> Result<()> {
    let c = handle(control)?;
    let t = handle(target)?;
    SIM.with(|s| s.borrow_mut().cz(c, t))
}

pub fn measure(q: i64) -> Result<i64> {
    let q = handle(q)?;
    SIM.with(|s| s.borrow_mut().measure(q))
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
        // |Φ+⟩: measure a then b correlate — deterministic path: H|0⟩→|+\⟩ measures 0, so both 0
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
        // Z|1⟩ = -|1⟩; measure still 1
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
}
