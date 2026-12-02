//! F-PH-06 — INTENT auctions / route-by-capability (in-process registry).
//! F-TR-05 — latency-aware route subset.

use std::cell::RefCell;
use std::collections::HashMap;

use crate::error::{Error, Result};
use crate::eval::Value;

#[derive(Debug, Clone)]
struct Offer {
    kind: String,
    confidence: f64,
    fuel: i64,
    /// Lower is better (ms-ish). Default MAX for legacy offers.
    latency: i64,
}

thread_local! {
    static OFFERS: RefCell<Vec<Offer>> = const { RefCell::new(Vec::new()) };
}

pub fn reset() {
    OFFERS.with(|o| o.borrow_mut().clear());
}

pub fn offer(kind: String, confidence: f64, fuel: i64) -> Result<()> {
    offer_lat(kind, confidence, fuel, i64::MAX)
}

pub fn offer_lat(kind: String, confidence: f64, fuel: i64, latency: i64) -> Result<()> {
    if kind.is_empty() {
        return Err(Error::Runtime {
            message: "intent_offer: kind must be non-empty".into(),
        });
    }
    if !(0.0..=1.0).contains(&confidence) {
        return Err(Error::Runtime {
            message: "intent_offer: confidence must be in [0,1]".into(),
        });
    }
    if fuel < 0 {
        return Err(Error::Runtime {
            message: "intent_offer: fuel must be >= 0".into(),
        });
    }
    if latency < 0 {
        return Err(Error::Runtime {
            message: "intent_offer_lat: latency must be >= 0".into(),
        });
    }
    OFFERS.with(|o| {
        o.borrow_mut().push(Offer {
            kind,
            confidence,
            fuel,
            latency,
        });
    });
    Ok(())
}

pub fn clear_offers() {
    reset();
}

pub fn offers_len() -> i64 {
    OFFERS.with(|o| o.borrow().len() as i64)
}

fn field_str(fields: &HashMap<String, Value>, key: &str) -> Result<String> {
    match fields.get(key) {
        Some(Value::Str(s)) => Ok(s.clone()),
        _ => Err(Error::Runtime {
            message: format!("intent_route: Intent missing Str `{key}`"),
        }),
    }
}

fn field_fuel(fields: &HashMap<String, Value>) -> Result<i64> {
    match fields.get("fuel") {
        Some(Value::Int(n)) => Ok(*n),
        _ => Err(Error::Runtime {
            message: "intent_route: Intent missing fuel".into(),
        }),
    }
}

fn wrap_winner(off: Offer, reply: String, body: String) -> Value {
    let mut ifields = HashMap::new();
    ifields.insert("kind".into(), Value::Str(off.kind));
    ifields.insert("confidence".into(), Value::Float(off.confidence));
    ifields.insert("reply".into(), Value::Str(reply));
    ifields.insert("body".into(), Value::Str(body));
    ifields.insert("fuel".into(), Value::Int(off.fuel));
    let intent_v = Value::Record {
        name: "Intent".into(),
        fields: ifields,
    };
    let mut some_fields = HashMap::new();
    some_fields.insert("0".into(), intent_v);
    Value::Record {
        name: "Some".into(),
        fields: some_fields,
    }
}

fn none() -> Value {
    Value::Record {
        name: "None".into(),
        fields: HashMap::new(),
    }
}

/// Pick best offer: same `kind`, `offer.fuel <= intent.fuel`, max confidence
/// (ties → lower fuel). Returns `Some(Intent)` or `None`.
pub fn route(intent: &Value) -> Result<Value> {
    route_with(intent, false)
}

/// F-TR-05 — prefer lower latency, then higher confidence.
pub fn route_fast(intent: &Value) -> Result<Value> {
    route_with(intent, true)
}

fn route_with(intent: &Value, prefer_latency: bool) -> Result<Value> {
    let Value::Record { name, fields } = intent else {
        return Err(Error::Runtime {
            message: "intent_route expects Intent".into(),
        });
    };
    if name != "Intent" {
        return Err(Error::Runtime {
            message: "intent_route expects Intent".into(),
        });
    }
    let kind = field_str(fields, "kind")?;
    let budget = field_fuel(fields)?;
    let reply = field_str(fields, "reply")?;
    let body = field_str(fields, "body").unwrap_or_default();

    let winner = OFFERS.with(|o| {
        let offers = o.borrow();
        let mut best: Option<Offer> = None;
        for off in offers.iter().filter(|off| off.kind == kind && off.fuel <= budget) {
            let take = match &best {
                None => true,
                Some(cur) => {
                    if prefer_latency {
                        off.latency < cur.latency
                            || (off.latency == cur.latency && off.confidence > cur.confidence)
                    } else {
                        off.confidence > cur.confidence
                            || (off.confidence == cur.confidence && off.fuel < cur.fuel)
                    }
                }
            };
            if take {
                best = Some(off.clone());
            }
        }
        best
    });

    Ok(match winner {
        Some(off) => wrap_winner(off, reply, body),
        None => none(),
    })
}
