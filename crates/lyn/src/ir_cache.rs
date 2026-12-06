//! F-TL-18 S12 — IR check cache: hash(source) → hit/miss on incremental check.

use std::collections::HashMap;
use std::hash::{Hash, Hasher};

use crate::ast::Module;
use crate::error::Result;

#[derive(Debug, Clone, Copy, PartialEq, Eq, serde::Serialize)]
#[serde(rename_all = "snake_case")]
pub enum CacheStatus {
    Hit,
    Miss,
}

#[derive(Debug, Clone, serde::Serialize)]
pub struct CacheReport {
    pub status: CacheStatus,
    pub source_hash: u64,
    pub hits: u64,
    pub misses: u64,
    pub module_name: String,
}

#[derive(Debug, Default)]
pub struct CheckCache {
    /// source hash → module name (proof we skipped re-check)
    entries: HashMap<u64, String>,
    hits: u64,
    misses: u64,
}

impl CheckCache {
    pub fn new() -> Self {
        Self::default()
    }

    pub fn hits(&self) -> u64 {
        self.hits
    }

    pub fn misses(&self) -> u64 {
        self.misses
    }

    pub fn clear(&mut self) {
        self.entries.clear();
        self.hits = 0;
        self.misses = 0;
    }
}

fn hash_source(source: &str) -> u64 {
    let mut h = std::collections::hash_map::DefaultHasher::new();
    source.hash(&mut h);
    h.finish()
}

/// Parse+check on miss; on hit skip check and report cached module name.
pub fn check_with_cache(source: &str, cache: &mut CheckCache) -> Result<(Module, CacheReport)> {
    let source_hash = hash_source(source);
    if let Some(name) = cache.entries.get(&source_hash).cloned() {
        cache.hits += 1;
        // Still parse for a Module return (cheap vs full check); skip `check::check`.
        let module = crate::parse(source)?;
        let report = CacheReport {
            status: CacheStatus::Hit,
            source_hash,
            hits: cache.hits,
            misses: cache.misses,
            module_name: name,
        };
        return Ok((module, report));
    }

    let module = crate::check_source(source)?;
    cache.misses += 1;
    cache
        .entries
        .insert(source_hash, module.name.clone());
    let report = CacheReport {
        status: CacheStatus::Miss,
        source_hash,
        hits: cache.hits,
        misses: cache.misses,
        module_name: module.name.clone(),
    };
    Ok((module, report))
}

/// Two-pass smoke: miss then hit; returns JSON array of reports.
pub fn smoke_hit_miss(source: &str) -> Result<String> {
    let mut cache = CheckCache::new();
    let (_, a) = check_with_cache(source, &mut cache)?;
    let (_, b) = check_with_cache(source, &mut cache)?;
    if a.status != CacheStatus::Miss || b.status != CacheStatus::Hit {
        return Err(crate::error::Error::Runtime {
            message: format!(
                "ir_cache smoke expected miss→hit, got {:?}/{:?}",
                a.status, b.status
            ),
        });
    }
    Ok(serde_json::to_string_pretty(&serde_json::json!({
        "first": a,
        "second": b,
        "hits": cache.hits(),
        "misses": cache.misses(),
    }))
    .expect("serialize"))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn miss_then_hit() {
        let src = "m cache_t\nf main()>I{^1}\n";
        let mut c = CheckCache::new();
        let (_, r1) = check_with_cache(src, &mut c).unwrap();
        assert_eq!(r1.status, CacheStatus::Miss);
        let (_, r2) = check_with_cache(src, &mut c).unwrap();
        assert_eq!(r2.status, CacheStatus::Hit);
        assert_eq!(c.hits(), 1);
        assert_eq!(c.misses(), 1);
    }

    #[test]
    fn edit_is_miss() {
        let mut c = CheckCache::new();
        let _ = check_with_cache("m a\nf main()>I{^1}\n", &mut c).unwrap();
        let (_, r) = check_with_cache("m a\nf main()>I{^2}\n", &mut c).unwrap();
        assert_eq!(r.status, CacheStatus::Miss);
        assert_eq!(c.misses(), 2);
    }
}
