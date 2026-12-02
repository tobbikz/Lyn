//! F-NS-08 — introspection of budget / tools / depth / clock.

use std::collections::HashMap;

use crate::eval::Value;

pub fn snapshot() -> Value {
    let mut fields = HashMap::new();
    fields.insert("quota".into(), Value::Int(crate::quota::left()));
    fields.insert("recursion".into(), Value::Int(crate::quota::recursion_depth()));
    fields.insert(
        "recursion_limit".into(),
        Value::Int(crate::quota::recursion_limit_get()),
    );
    fields.insert("world".into(), Value::Int(crate::mem::world_depth()));
    fields.insert("sandbox".into(), Value::Int(crate::sandbox::depth()));
    fields.insert(
        "sandbox_on".into(),
        Value::Bool(crate::sandbox::active()),
    );
    fields.insert("clock".into(), Value::Int(crate::clock::now()));
    fields.insert("fuel".into(), Value::Int(crate::eval::contract_fuel_left()));
    fields.insert("lod".into(), Value::Int(crate::lod::get()));
    fields.insert("skills".into(), Value::Int(crate::skill::len()));
    fields.insert("scars".into(), Value::Int(crate::scar::len()));
    Value::Record {
        name: "Introspect".into(),
        fields,
    }
}
