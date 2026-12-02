//! Tiny CPU state-vector simulator (≤ 3 qubits). Backend for effect `quantum`.

use std::cell::RefCell;
use std::f64::consts::FRAC_1_SQRT_2;

use crate::error::{Error, Result};

const MAX_QUBITS: usize = 3;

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
    fn add(self, o: Self) -> Self {
        Self {
            re: self.re + o.re,
            im: self.im + o.im,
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
        if self.n >= MAX_QUBITS {
            return Err(Error::Runtime {
                message: format!("quantum sim supports at most {MAX_QUBITS} qubits"),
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

    fn gate1(&mut self, q: u8, f: impl Fn(C, C) -> (C, C)) -> Result<()> {
        let q = q as usize;
        if q >= self.n {
            return Err(Error::Runtime {
                message: format!("bad qubit {q}"),
            });
        }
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

    fn measure(&mut self, q: u8) -> Result<i64> {
        let q = q as usize;
        if q >= self.n {
            return Err(Error::Runtime {
                message: format!("bad qubit {q}"),
            });
        }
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

pub fn qalloc() -> Result<i64> {
    SIM.with(|s| Ok(i64::from(s.borrow_mut().alloc()?)))
}

pub fn h(q: i64) -> Result<()> {
    if q < 0 || q > 255 {
        return Err(Error::Runtime {
            message: "bad qubit handle".into(),
        });
    }
    SIM.with(|s| s.borrow_mut().h(q as u8))
}

pub fn x(q: i64) -> Result<()> {
    if q < 0 || q > 255 {
        return Err(Error::Runtime {
            message: "bad qubit handle".into(),
        });
    }
    SIM.with(|s| s.borrow_mut().x(q as u8))
}

pub fn measure(q: i64) -> Result<i64> {
    if q < 0 || q > 255 {
        return Err(Error::Runtime {
            message: "bad qubit handle".into(),
        });
    }
    SIM.with(|s| s.borrow_mut().measure(q as u8))
}
