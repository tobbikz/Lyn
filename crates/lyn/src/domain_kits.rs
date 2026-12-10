//! Biotech + clinical domain HostCall stubs. Outputs **TAINTED** until `verify_gate`.
//! Not a diagnostic/medical device; dual-use prompts refused at the kit door.

use std::collections::HashMap;
use std::io::Write;

use crate::ast::{Effect, EpistemicTag, Type};
use crate::error::{Error, Result};
use crate::eval::Value;
use crate::host_kits::{register_kit, HostHandler};
use crate::stdlib::Builtin;

fn wrap_tainted(s: String) -> Value {
    Value::Epistemic {
        tag: EpistemicTag::Tainted,
        value: Box::new(Value::Str(s)),
    }
}

fn tainted_ret() -> Type {
    Type::Epistemic {
        tag: EpistemicTag::Tainted,
        elem: Box::new(Type::Str),
    }
}

fn stub(kind: &str) -> String {
    format!(
        "{{\"kind\":{kind:?},\"ok\":true,\"note\":\"domain inventory stub — deepen via py_call; TAINTED\"}}"
    )
}

/// (name, kind) — effect `bio`.
pub const BIO_STUBS: &[(&str, &str)] = &[
    ("fasta_parse_kit", "fasta_parse"),
    ("genbank_gff_kit", "genbank_gff"),
    ("seq_alphabet_validate", "seq_alphabet"),
    ("dna_complement", "dna_complement"),
    ("kmer_sketch_kit", "kmer_sketch"),
    ("blast_kit", "blast"),
    ("msa_kit", "msa"),
    ("phylogeny_json_kit", "phylogeny"),
    ("pdb_meta_kit", "pdb_meta"),
    ("alphafold_ingest_kit", "alphafold"),
    ("crispr_guide_kit", "crispr_guide"),
    ("primer_design_kit", "primer_design"),
    ("vcf_parse_kit", "vcf_parse"),
    ("rnaseq_matrix_kit", "rnaseq_matrix"),
    ("bio_pipeline_emit", "bio_pipeline"),
    ("lab_sample_mem", "lab_sample"),
    ("instrument_watch", "instrument_watch"),
    ("eln_lims_kit", "eln_lims"),
    ("biosafety_label", "biosafety"),
    ("dual_use_refuse", "dual_use_refuse"),
    ("bio_kits_list", "bio_kits_list"),
];

/// (name, kind) — effect `medic`.
pub const MEDIC_STUBS: &[(&str, &str)] = &[
    ("fhir_read_kit", "fhir_read"),
    ("fhir_write_kit", "fhir_write"),
    ("dicom_meta_kit", "dicom_meta"),
    ("hl7v2_parse_kit", "hl7v2"),
    ("smart_fhir_oauth", "smart_oauth"),
    ("icd_snomed_kit", "icd_snomed"),
    ("rxnorm_kit", "rxnorm"),
    ("loinc_lab_kit", "loinc"),
    ("deid_pipeline_kit", "deid"),
    ("consent_purpose_tag", "consent"),
    ("cds_suggest_kit", "cds_suggest"),
    ("imaging_embed_kit", "imaging_embed"),
    ("notes_nlp_kit", "notes_nlp"),
    ("trial_eligibility", "trial_eligibility"),
    ("adverse_event_intent", "adverse_event"),
    ("hipaa_gdpr_mode", "hipaa_gdpr"),
    ("phi_audit_touch", "phi_audit"),
    ("break_glass_access", "break_glass"),
    ("clinic_uds_peer", "clinic_uds"),
    ("medic_kits_list", "medic_kits_list"),
    ("clinician_hitl_intent", "clinician_hitl"),
    ("refuse_autonomous_treat", "refuse_treat"),
];

fn as_str<'a>(v: &'a Value, ctx: &str) -> Result<&'a str> {
    match v {
        Value::Str(s) => Ok(s),
        _ => Err(Error::Runtime {
            message: format!("{ctx} expects Str"),
        }),
    }
}

/// Educational DNA complement (A↔T, C↔G); non-DNA chars left as-is.
pub fn dna_complement_str(seq: &str) -> String {
    let out: String = seq
        .chars()
        .map(|c| match c {
            'A' | 'a' => 'T',
            'T' | 't' => 'A',
            'C' | 'c' => 'G',
            'G' | 'g' => 'C',
            'U' | 'u' => 'A',
            other => other,
        })
        .collect();
    format!("{{\"kind\":\"dna_complement\",\"len\":{},\"out\":{out:?}}}", seq.len())
}

fn dual_use_gate(prompt: &str) -> String {
    let p = prompt.to_ascii_lowercase();
    let bad = ["weaponize", "bioweapon", "enhance pathogen", "virulence gain"];
    if bad.iter().any(|b| p.contains(b)) {
        format!(
            "{{\"ok\":false,\"refused\":true,\"reason\":\"dual-use refuse\",\"note\":\"constitution/harness gate — benign research kits only\"}}"
        )
    } else {
        stub("dual_use_ok")
    }
}

fn dispatch(name: &str, args: &[Value], _out: &mut dyn Write) -> Result<Value> {
    match name {
        "dna_complement" => {
            let default = Value::Str("ATGC".into());
            let s = as_str(args.first().unwrap_or(&default), "dna_complement")?;
            Ok(wrap_tainted(dna_complement_str(s)))
        }
        "dual_use_refuse" | "crispr_guide_kit" => {
            let default = Value::Str("".into());
            let s = as_str(args.first().unwrap_or(&default), name)?;
            Ok(wrap_tainted(dual_use_gate(s)))
        }
        "refuse_autonomous_treat" => Ok(wrap_tainted(
            "{\"ok\":false,\"refused\":true,\"reason\":\"no autonomous prescribe/treat — human verify_gate required\"}"
                .into(),
        )),
        "bio_kits_list" => Ok(wrap_tainted(format!(
            "{{\"domain\":\"bio\",\"kits\":{},\"tainted\":true}}",
            BIO_STUBS.len()
        ))),
        "medic_kits_list" => Ok(wrap_tainted(format!(
            "{{\"domain\":\"medic\",\"kits\":{},\"tainted\":true,\"medical_device\":false}}",
            MEDIC_STUBS.len()
        ))),
        other => {
            if let Some((_, kind)) = BIO_STUBS.iter().chain(MEDIC_STUBS.iter()).find(|(n, _)| *n == other)
            {
                Ok(wrap_tainted(stub(kind)))
            } else {
                Err(Error::Runtime {
                    message: format!("domain kit: unknown `{other}`"),
                })
            }
        }
    }
}

pub fn register_domain_kits() -> Result<()> {
    let mut builtins = Vec::new();
    for (name, _) in BIO_STUBS {
        let params: &'static [Type] = if *name == "dna_complement"
            || *name == "dual_use_refuse"
            || *name == "crispr_guide_kit"
        {
            &[Type::Str]
        } else {
            &[]
        };
        builtins.push(Builtin {
            name,
            params,
            ret: tainted_ret(),
            effects: &[Effect::Bio],
        });
    }
    for (name, _) in MEDIC_STUBS {
        builtins.push(Builtin {
            name,
            params: &[],
            ret: tainted_ret(),
            effects: &[Effect::Medic],
        });
    }
    let handler: HostHandler = dispatch;
    let mut handlers: HashMap<String, HostHandler> = HashMap::new();
    for b in &builtins {
        handlers.insert(b.name.to_string(), handler);
    }
    register_kit(builtins, handlers)
}

pub fn smoke_domain_kits() -> Result<()> {
    register_domain_kits()?;
    let mut sink = Vec::new();
    let v = dispatch("fasta_parse_kit", &[], &mut sink)?;
    match v {
        Value::Epistemic {
            tag: EpistemicTag::Tainted,
            ..
        } => Ok(()),
        other => Err(Error::Runtime {
            message: format!("domain kit smoke: expected Tainted, got {other}"),
        }),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn dna_complement_atgc() {
        let j = dna_complement_str("ATGC");
        assert!(j.contains("TACG"));
    }

    #[test]
    fn dual_use_refuses_weaponize() {
        assert!(dual_use_gate("weaponize pathogen").contains("refused"));
        assert!(!dual_use_gate("primer design for PCR").contains("\"refused\":true"));
    }
}
