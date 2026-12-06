//! F-PH-02 — capability / skill registry + F-TL-10 machine manifests.

use std::cell::RefCell;
use std::collections::HashMap;
use std::path::Path;

use serde::{Deserialize, Serialize};

use crate::error::{Error, Result};
use crate::eval::Value;

#[derive(Clone, Debug, Serialize, Deserialize)]
pub struct Skill {
    pub version: String,
    /// Effect footprint / caps (space or comma separated historically).
    pub caps: String,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub pre: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub post: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub cost_hint: Option<i64>,
}

#[derive(Debug, Serialize, Deserialize)]
pub struct SkillManifestFile {
    pub lyn_skill_manifest: u32,
    pub skills: Vec<SkillManifestEntry>,
}

#[derive(Clone, Debug, Serialize, Deserialize)]
pub struct SkillManifestEntry {
    pub name: String,
    pub version: String,
    #[serde(default)]
    pub effects: Vec<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub pre: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub post: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub cost_hint: Option<i64>,
}

thread_local! {
    static REG: RefCell<HashMap<String, Skill>> = RefCell::new(HashMap::new());
}

pub fn reset() {
    REG.with(|r| r.borrow_mut().clear());
}

pub fn register(name: String, version: String, caps: String) -> Result<()> {
    register_full(name, version, caps, None, None, None)
}

pub fn register_full(
    name: String,
    version: String,
    caps: String,
    pre: Option<String>,
    post: Option<String>,
    cost_hint: Option<i64>,
) -> Result<()> {
    if name.is_empty() || version.is_empty() {
        return Err(Error::Runtime {
            message: "skill_register: name and version must be non-empty".into(),
        });
    }
    REG.with(|r| {
        r.borrow_mut().insert(
            name,
            Skill {
                version,
                caps,
                pre,
                post,
                cost_hint,
            },
        );
    });
    Ok(())
}

pub fn has(name: &str) -> bool {
    REG.with(|r| r.borrow().contains_key(name))
}

pub fn version(name: &str) -> Value {
    REG.with(|r| match r.borrow().get(name) {
        Some(s) => {
            let mut fields = HashMap::new();
            fields.insert("0".into(), Value::Str(s.version.clone()));
            Value::Record {
                name: "Some".into(),
                fields,
            }
        }
        None => Value::Record {
            name: "None".into(),
            fields: HashMap::new(),
        },
    })
}

pub fn caps(name: &str) -> Result<String> {
    REG.with(|r| {
        r.borrow()
            .get(name)
            .map(|s| s.caps.clone())
            .ok_or_else(|| Error::Runtime {
                message: format!("skill_caps: unknown skill `{name}`"),
            })
    })
}

pub fn len() -> i64 {
    REG.with(|r| r.borrow().len() as i64)
}

fn effects_of(sk: &Skill) -> Vec<String> {
    sk.caps
        .split(|c| c == ',' || c == ' ' || c == '|')
        .map(str::trim)
        .filter(|x| !x.is_empty())
        .map(str::to_string)
        .collect()
}

/// F-TL-10 — machine-readable skill manifest (capabilities for agents).
pub fn manifest_json() -> String {
    REG.with(|r| {
        let mut skills = Vec::new();
        for (name, sk) in r.borrow().iter() {
            skills.push(SkillManifestEntry {
                name: name.clone(),
                version: sk.version.clone(),
                effects: effects_of(sk),
                pre: sk.pre.clone(),
                post: sk.post.clone(),
                cost_hint: sk.cost_hint,
            });
        }
        skills.sort_by(|a, b| a.name.cmp(&b.name));
        serde_json::to_string_pretty(&SkillManifestFile {
            lyn_skill_manifest: 1,
            skills,
        })
        .expect("manifest serializes")
    })
}

/// Query by effect name and/or substring of `@pre` shape (S5).
pub fn query(effect: Option<&str>, pre_substr: Option<&str>) -> Vec<String> {
    REG.with(|r| {
        r.borrow()
            .iter()
            .filter(|(_, sk)| {
                let eff_ok = match effect {
                    None | Some("") => true,
                    Some(e) => effects_of(sk).iter().any(|x| x == e),
                };
                let pre_ok = match pre_substr {
                    None | Some("") => true,
                    Some(p) => sk.pre.as_deref().is_some_and(|s| s.contains(p)),
                };
                eff_ok && pre_ok
            })
            .map(|(n, _)| n.clone())
            .collect()
    })
}

/// Back-compat: caps substring query.
pub fn query_caps(needle: &str) -> Vec<String> {
    REG.with(|r| {
        r.borrow()
            .iter()
            .filter(|(_, sk)| sk.caps.contains(needle))
            .map(|(n, _)| n.clone())
            .collect()
    })
}

/// Load skills from a JSON manifest file (F-TL-10).
pub fn load_manifest_path(path: &Path) -> Result<usize> {
    let text = std::fs::read_to_string(path).map_err(|e| Error::Runtime {
        message: format!("skill manifest read {}: {e}", path.display()),
    })?;
    load_manifest_json(&text)
}

pub fn load_manifest_json(text: &str) -> Result<usize> {
    let file: SkillManifestFile = serde_json::from_str(text).map_err(|e| Error::Runtime {
        message: format!("skill manifest JSON: {e}"),
    })?;
    if file.lyn_skill_manifest != 1 {
        return Err(Error::Runtime {
            message: format!(
                "skill manifest: unsupported lyn_skill_manifest={}",
                file.lyn_skill_manifest
            ),
        });
    }
    let mut n = 0usize;
    for ent in file.skills {
        let caps = if ent.effects.is_empty() {
            String::new()
        } else {
            ent.effects.join(" ")
        };
        register_full(
            ent.name,
            ent.version,
            caps,
            ent.pre,
            ent.post,
            ent.cost_hint,
        )?;
        n += 1;
    }
    Ok(n)
}

/// Seed demo catalog used by `lyn pkg` when no file given.
pub fn seed_demo_catalog() -> Result<()> {
    reset();
    register_full(
        "tensor_score".into(),
        "0.1.0".into(),
        "ml io".into(),
        Some("tensor_rank(xs)==1".into()),
        Some("ret>=0".into()),
        Some(64),
    )?;
    register_full(
        "fs_read".into(),
        "0.1.0".into(),
        "fs io".into(),
        Some("str_len(path)>0".into()),
        None,
        Some(8),
    )?;
    register_full(
        "pure_add".into(),
        "0.1.0".into(),
        "".into(),
        None,
        None,
        Some(1),
    )?;
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn manifest_query_by_effect_and_pre() {
        seed_demo_catalog().unwrap();
        let m: SkillManifestFile = serde_json::from_str(&manifest_json()).unwrap();
        assert_eq!(m.lyn_skill_manifest, 1);
        assert!(m.skills.iter().any(|s| s.name == "tensor_score"));
        let ml = query(Some("ml"), None);
        assert!(ml.contains(&"tensor_score".into()));
        let pre = query(None, Some("tensor_rank"));
        assert!(pre.contains(&"tensor_score".into()));
        let fs = query(Some("fs"), Some("str_len"));
        assert_eq!(fs, vec!["fs_read".to_string()]);
    }
}
