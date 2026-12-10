//! Domain HostCall stubs (bio/medic/climate/robotics/finance/wire).
//! Outputs **TAINTED** until `verify_gate`. Not a medical device; dual-use refused.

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

/// Wire mesh helpers — effect `net` (INTENT-only discipline).
pub const WIRE_STUBS: &[(&str, &str)] = &[
    ("wire_runtime_adapters", "wire_adapters"),
    ("wire_ir_pretty", "wire_ir_pretty"),
    ("wire_federation_mtls", "wire_federation"),
    ("wire_schema_migrate", "wire_schema"),
    ("wire_presence_roster", "wire_roster"),
    ("wire_prose_translator", "wire_prose_xlator"),
    ("wire_audit_replay", "wire_audit_ui"),
    ("wire_reject_embeddings", "wire_no_embeddings"),
    ("wire_fleet_dogfood", "wire_fleet_dogfood"),
    ("wire_readme_honesty", "wire_readme"),
];

pub const CLIMATE_STUBS: &[(&str, &str)] = &[
    ("weather_api_kit", "weather_api"),
    ("netcdf_grib_kit", "netcdf_grib"),
    ("carbon_intensity_kit", "carbon_intensity"),
    ("grid_load_kit", "grid_load"),
    ("renewables_telemetry", "renewables"),
    ("carbon_ledger_mem", "carbon_ledger"),
    ("raster_meta_kit", "raster_meta"),
    ("climate_scenario_yaml", "climate_scenario"),
    ("energy_price_kit", "energy_price"),
    ("air_quality_kit", "air_quality"),
    ("climate_kits_list", "climate_kits_list"),
];

pub const ROBOTICS_STUBS: &[(&str, &str)] = &[
    ("ros2_bridge_kit", "ros2"),
    ("joint_twist_types", "joint_twist"),
    ("urdf_meta_kit", "urdf"),
    ("robot_sim_kit", "robot_sim"),
    ("actuator_serial_kit", "actuator_serial"),
    ("camera_depth_stub", "camera_depth"),
    ("pid_controller_demo", "pid_demo"),
    ("trajectory_intent", "trajectory"),
    ("estop_interrupt", "estop"),
    ("slam_map_ingest", "slam_map"),
    ("robot_fleet_peer", "robot_fleet"),
    ("robotics_kits_list", "robotics_kits_list"),
];

pub const FINANCE_STUBS: &[(&str, &str)] = &[
    ("ohlc_market_kit", "ohlc"),
    ("order_ticket_intent", "order_ticket"),
    ("paper_trading_ledger", "paper_ledger"),
    ("risk_limits_contract", "risk_limits"),
    ("pnl_nav_report", "pnl_nav"),
    ("fx_rate_kit", "fx_rate"),
    ("portfolio_positions", "portfolio"),
    ("broker_rest_kit", "broker_rest"),
    ("settlement_audit", "settlement"),
    ("account_secret_label", "account_secret"),
    ("finance_kill_switch", "kill_switch"),
    ("finance_kits_list", "finance_kits_list"),
];

pub const LAW_STUBS: &[(&str, &str)] = &[
    ("statute_ingest_kit", "statute_ingest"),
    ("clause_segmenter_kit", "clause_segmenter"),
    ("obligation_extract", "obligation"),
    ("citation_graph_mem", "citation_graph"),
    ("jurisdiction_label", "jurisdiction"),
    ("privileged_matter_tag", "privileged"),
    ("legal_verify_before_send", "legal_verify_send"),
    ("compliance_checklist", "compliance"),
    ("ediscovery_export", "ediscovery"),
    ("court_calendar_intent", "court_calendar"),
    ("template_agreement_fill", "template_fill"),
    ("refuse_uol_prompts", "refuse_uol"),
    ("law_kits_list", "law_kits_list"),
];

/// Future domain backlog doors (inventory only — deepen as planned ids).
pub const FUTURE_STUBS: &[(&str, &str)] = &[
    ("future_space_kit", "space"),
    ("future_education_kit", "education"),
    ("future_manufacturing_kit", "manufacturing"),
    ("future_logistics_kit", "logistics"),
    ("future_materials_kit", "materials"),
    ("future_agriculture_kit", "agriculture"),
    ("future_mobility_kit", "mobility"),
    ("future_semiconductors_kit", "semiconductors"),
    ("future_cyber_defense_kit", "cyber_defense"),
    ("future_identity_kit", "identity"),
    ("future_ocean_kit", "ocean"),
    ("future_simulation_kit", "simulation"),
    ("future_media_kit", "media"),
    ("future_accessibility_kit", "accessibility"),
    ("future_science_ops_kit", "science_ops"),
    ("future_domains_list", "future_domains_list"),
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
        "wire_reject_embeddings" => Ok(wrap_tainted(
            "{\"ok\":false,\"refused\":true,\"reason\":\"E54x — opaque embeddings are not wire protocol; use lyn_intent/lyn_ir\"}"
                .into(),
        )),
        "estop_interrupt" => Ok(wrap_tainted(
            "{\"ok\":true,\"estop\":true,\"note\":\"constitution hard interrupt — motion gated\"}".into(),
        )),
        "climate_kits_list" => Ok(wrap_tainted(format!(
            "{{\"domain\":\"climate\",\"kits\":{}}}",
            CLIMATE_STUBS.len()
        ))),
        "robotics_kits_list" => Ok(wrap_tainted(format!(
            "{{\"domain\":\"robotics\",\"kits\":{},\"weapons\":false}}",
            ROBOTICS_STUBS.len()
        ))),
        "finance_kits_list" => Ok(wrap_tainted(format!(
            "{{\"domain\":\"finance\",\"kits\":{},\"paper_first\":true}}",
            FINANCE_STUBS.len()
        ))),
        "finance_kill_switch" => Ok(wrap_tainted(
            "{\"ok\":true,\"kill_switch\":true,\"note\":\"risk breach → degrade_route / halt paper orders\"}"
                .into(),
        )),
        "refuse_uol_prompts" => Ok(wrap_tainted(
            "{\"ok\":false,\"refused\":true,\"reason\":\"unauthorized practice of law — not legal advice\"}"
                .into(),
        )),
        "law_kits_list" => Ok(wrap_tainted(format!(
            "{{\"domain\":\"law\",\"kits\":{},\"legal_advice\":false}}",
            LAW_STUBS.len()
        ))),
        "future_domains_list" => Ok(wrap_tainted(format!(
            "{{\"domain\":\"future\",\"kits\":{},\"note\":\"backlog doors — not product bar\"}}",
            FUTURE_STUBS.len().saturating_sub(1)
        ))),
        other => {
            let hit = BIO_STUBS
                .iter()
                .chain(MEDIC_STUBS.iter())
                .chain(WIRE_STUBS.iter())
                .chain(CLIMATE_STUBS.iter())
                .chain(ROBOTICS_STUBS.iter())
                .chain(FINANCE_STUBS.iter())
                .chain(LAW_STUBS.iter())
                .chain(FUTURE_STUBS.iter())
                .find(|(n, _)| *n == other);
            if let Some((_, kind)) = hit {
                Ok(wrap_tainted(stub(kind)))
            } else {
                Err(Error::Runtime {
                    message: format!("domain kit: unknown `{other}`"),
                })
            }
        }
    }
}

fn push_stubs(
    builtins: &mut Vec<Builtin>,
    stubs: &'static [(&'static str, &'static str)],
    effects: &'static [Effect],
    str_arg: bool,
) {
    for (name, _) in stubs {
        let params: &'static [Type] = if str_arg
            && (*name == "dna_complement"
                || *name == "dual_use_refuse"
                || *name == "crispr_guide_kit")
        {
            &[Type::Str]
        } else {
            &[]
        };
        builtins.push(Builtin {
            name,
            params,
            ret: tainted_ret(),
            effects,
        });
    }
}

pub fn register_domain_kits() -> Result<()> {
    let mut builtins = Vec::new();
    push_stubs(&mut builtins, BIO_STUBS, &[Effect::Bio], true);
    push_stubs(&mut builtins, MEDIC_STUBS, &[Effect::Medic], false);
    push_stubs(&mut builtins, WIRE_STUBS, &[Effect::Net], false);
    push_stubs(&mut builtins, CLIMATE_STUBS, &[Effect::Climate], false);
    push_stubs(&mut builtins, ROBOTICS_STUBS, &[Effect::Robotics], false);
    push_stubs(&mut builtins, FINANCE_STUBS, &[Effect::Finance], false);
    push_stubs(&mut builtins, LAW_STUBS, &[Effect::Law], false);
    push_stubs(&mut builtins, FUTURE_STUBS, &[Effect::Io], false);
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
