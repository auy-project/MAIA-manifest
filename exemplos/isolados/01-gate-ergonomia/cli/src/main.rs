use gate_core::{
    cancel_gate, Actor, CancelRequest, Effect, Field, GateCode, Hint, Invoice, InvoiceStatus,
    Role, Verdict, MAX_REASON,
};
use std::collections::BTreeMap;
use std::time::Instant;

fn main() {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let command = args.first().map(String::as_str).unwrap_or("ctx");
    let code = match command {
        "cancel" => cancel_cmd(&args[1..]),
        "self-test" => self_test_cmd(),
        "verify" => {
            println!("{}", verify_report());
            0
        },
        "demo" => {
            let (verdict, reproduce) = cancel_case(&store(), 7, 3, Role::Clerk, 12);
            println!("{}", render(verdict, &reproduce));
            0
        },
        "ctx" => {
            println!("MODULE.md");
            println!("core/src/lib.rs");
            println!("cli/src/main.rs");
            println!("boundary-contract.json");
            println!("README.md");
            println!("---");
            println!("./run.sh verify");
            0
        },
        other => {
            eprintln!("comando desconhecido: {other}");
            eprintln!("uso: gate-cli cancel|self-test|verify|demo|ctx");
            2
        },
    };
    std::process::exit(code);
}

fn store() -> BTreeMap<u64, Invoice> {
    let mut invoices = BTreeMap::new();
    invoices.insert(7, Invoice { id: 7, status: InvoiceStatus::Open, version: 3 });
    invoices.insert(8, Invoice { id: 8, status: InvoiceStatus::Cancelled, version: 5 });
    invoices.insert(9, Invoice { id: 9, status: InvoiceStatus::Open, version: u64::MAX });
    invoices
}

fn arg<'a>(args: &'a [String], name: &str) -> Option<&'a str> {
    args.iter()
        .position(|a| a == name)
        .and_then(|i| args.get(i + 1))
        .map(String::as_str)
}

fn role_from_str(value: &str) -> Role {
    match value {
        "admin" => Role::Admin,
        "clerk" => Role::Clerk,
        _ => Role::Viewer,
    }
}

fn role_str(role: Role) -> &'static str {
    match role {
        Role::Admin => "admin",
        Role::Clerk => "clerk",
        Role::Viewer => "viewer",
    }
}

fn cancel_case(
    store: &BTreeMap<u64, Invoice>,
    invoice: u64,
    expected_version: u64,
    role: Role,
    reason_len: usize,
) -> (Verdict, String) {
    let request = CancelRequest {
        invoice_id: invoice,
        expected_version,
        reason_len,
        actor: Actor { id: 1, role },
    };
    let verdict = cancel_gate(store.get(&invoice).copied(), request);
    let reproduce = format!(
        "gate-cli cancel --invoice {invoice} --version {expected_version} --role {} --reason-len {reason_len}",
        role_str(role)
    );
    (verdict, reproduce)
}

fn cancel_cmd(args: &[String]) -> i32 {
    let invoice = arg(args, "--invoice").and_then(|v| v.parse().ok()).unwrap_or(0);
    let version = arg(args, "--version").and_then(|v| v.parse().ok()).unwrap_or(0);
    let role = role_from_str(arg(args, "--role").unwrap_or("viewer"));
    let reason_len = arg(args, "--reason-len")
        .and_then(|v| v.parse().ok())
        .unwrap_or(12);
    let (verdict, reproduce) = cancel_case(&store(), invoice, version, role, reason_len);
    println!("{}", render(verdict, &reproduce));
    exit_for(verdict)
}

fn exit_for(verdict: Verdict) -> i32 {
    match verdict {
        Verdict::Pass(_) => 0,
        Verdict::Fail(f) => match f.code {
            GateCode::NotFound => 3,
            GateCode::AlreadyCancelled | GateCode::VersionMismatch | GateCode::VersionExhausted => 4,
            GateCode::Unauthorized
            | GateCode::ReasonEmpty
            | GateCode::ReasonTooLong => 2,
        },
    }
}

fn code_of(verdict: Verdict) -> Option<GateCode> {
    match verdict {
        Verdict::Pass(_) => None,
        Verdict::Fail(f) => Some(f.code),
    }
}

fn expect_pass(name: &str, verdict: Verdict, version: u64, failures: &mut Vec<String>) {
    match verdict {
        Verdict::Pass(plan) if plan.new_version == version && plan.effect == Effect::Consequential => {},
        _ => failures.push(format!("{name}: esperava pass com versão {version}")),
    }
}

fn expect_fail(name: &str, verdict: Verdict, code: GateCode, failures: &mut Vec<String>) {
    if code_of(verdict) != Some(code) {
        failures.push(format!("{name}: esperava {}", code_str(code)));
    }
}

fn self_test_collect() -> Vec<String> {
    let invoices = store();
    let mut failures = Vec::new();

    expect_pass("cancel_ok", cancel_case(&invoices, 7, 3, Role::Clerk, 12).0, 4, &mut failures);
    expect_pass("cancel_admin", cancel_case(&invoices, 7, 3, Role::Admin, 12).0, 4, &mut failures);
    expect_fail("cancel_twice_must_fail", cancel_case(&invoices, 8, 5, Role::Clerk, 12).0, GateCode::AlreadyCancelled, &mut failures);
    expect_fail("cancel_stale_must_fail", cancel_case(&invoices, 7, 2, Role::Clerk, 12).0, GateCode::VersionMismatch, &mut failures);
    expect_fail("cancel_unauthorized_must_fail", cancel_case(&invoices, 7, 3, Role::Viewer, 12).0, GateCode::Unauthorized, &mut failures);
    expect_fail("cancel_empty_reason_must_fail", cancel_case(&invoices, 7, 3, Role::Clerk, 0).0, GateCode::ReasonEmpty, &mut failures);
    expect_fail("cancel_long_reason_must_fail", cancel_case(&invoices, 7, 3, Role::Clerk, MAX_REASON + 1).0, GateCode::ReasonTooLong, &mut failures);
    expect_fail("cancel_exhausted_must_fail", cancel_case(&invoices, 9, u64::MAX, Role::Clerk, 12).0, GateCode::VersionExhausted, &mut failures);
    expect_fail("cancel_missing_must_fail", cancel_case(&invoices, 99, 1, Role::Clerk, 12).0, GateCode::NotFound, &mut failures);

    failures
}

fn self_test_cmd() -> i32 {
    let failures = self_test_collect();
    if failures.is_empty() {
        println!("self-test: 9 casos ok");
        0
    } else {
        for failure in &failures {
            eprintln!("FALHA {failure}");
        }
        1
    }
}

fn verify_report() -> String {
    let started = Instant::now();
    let failures = self_test_collect();
    let ms = started.elapsed().as_millis() as u64;
    let (gate_status, pass, fail) = if failures.is_empty() {
        ("pass", 1, 0)
    } else {
        ("fail", 0, 1)
    };
    format!(
        concat!(
            "{{\"schema\":\"gate-report/1\",\"catalog_version\":\"maia-0.1\",\"adoption\":\"system\",",
            "\"gates\":[",
            "{{\"id\":\"invoice.cancel\",\"status\":\"{gate_status}\",",
            "\"claim\":\"Pass só existe com nota, versão, autorização e motivo válidos\",",
            "\"not_proven\":\"que a política de negócio é a correta para o mundo\",",
            "\"file\":null,\"line\":null,\"hint\":\"corrija a entrada ou registre waiver com dono\",\"ms\":{ms}}},",
            "{{\"id\":\"evidence.semantic\",\"status\":\"not_verified\",",
            "\"claim\":\"uso no nível E declarado\",\"not_proven\":\"uso real por populações diversas\",",
            "\"file\":null,\"line\":null,\"hint\":\"declare E1 ou registre uma sessão E2/E3\",\"ms\":0}}",
            "],\"not_run\":[",
            "{{\"gate\":\"semantic.contract\",\"required_at\":\"system\",\"reason\":\"exemplo de gate puro, sem superfície de produto\"}},",
            "{{\"gate\":\"semantic.exhaustive\",\"required_at\":\"system\",\"reason\":\"exemplo de gate puro, sem projeções de produto\"}}",
            "],\"waivers\":[],\"summary\":{{\"pass\":{pass},\"fail\":{fail},\"not_verified\":1,\"waived\":0,\"not_run\":2}}}}"
        ),
        gate_status = gate_status,
        ms = ms,
        pass = pass,
        fail = fail,
    )
}

fn render(verdict: Verdict, reproduce: &str) -> String {
    match verdict {
        Verdict::Pass(plan) => format!(
            "{{\"verdict\":\"pass\",\"invoice_id\":{},\"new_version\":{},\"effect\":\"{}\",\"semantic\":{}}}",
            plan.invoice_id,
            plan.new_version,
            effect_str(plan.effect),
            pass_semantic(plan.invoice_id),
        ),
        Verdict::Fail(failure) => format!(
            concat!(
                "{{\"verdict\":\"fail\",\"error\":{{",
                "\"code\":\"{}\",\"message\":\"{}\",\"reproduce\":\"{}\",",
                "\"hint\":\"{}\",\"retryable\":{},\"field\":\"{}\"",
                "}},\"semantic\":{}}}"
            ),
            code_str(failure.code),
            message(failure.code),
            escape(reproduce),
            hint(failure.hint),
            failure.retryable,
            field_str(failure.field),
            fail_semantic(failure.code),
        ),
    }
}

fn effect_str(effect: Effect) -> &'static str {
    match effect {
        Effect::None => "none",
        Effect::Read => "read",
        Effect::Write => "write",
        Effect::Consequential => "consequential",
    }
}

fn field_str(field: Field) -> &'static str {
    match field {
        Field::Invoice => "invoice",
        Field::Version => "version",
        Field::Reason => "reason",
        Field::Actor => "actor",
    }
}

fn hint(hint: Hint) -> &'static str {
    match hint {
        Hint::ChooseAnotherInvoice => "escolha outra nota ou confirme o estado atual",
        Hint::ProvideReason => "informe um motivo entre 1 e 200 caracteres",
        Hint::RequestAccess => "peça a autorização invoice.cancel ao dono da política",
        Hint::RefreshVersion => "releia a nota e repita com a versão atual",
        Hint::NoRetry => "a versão da nota esgotou; abra uma decisão de migração",
    }
}

fn code_str(code: GateCode) -> &'static str {
    match code {
        GateCode::NotFound => "invoice.not_found",
        GateCode::AlreadyCancelled => "invoice.already_cancelled",
        GateCode::ReasonEmpty => "invoice.reason_empty",
        GateCode::ReasonTooLong => "invoice.reason_too_long",
        GateCode::Unauthorized => "auth.unauthorized",
        GateCode::VersionMismatch => "invoice.version_mismatch",
        GateCode::VersionExhausted => "invoice.version_exhausted",
    }
}

fn message(code: GateCode) -> &'static str {
    match code {
        GateCode::NotFound => "Nota não encontrada",
        GateCode::AlreadyCancelled => "Nota já está cancelada",
        GateCode::ReasonEmpty => "Motivo vazio",
        GateCode::ReasonTooLong => "Motivo acima de 200 caracteres",
        GateCode::Unauthorized => "Ator sem autorização para cancelar",
        GateCode::VersionMismatch => "Versão da nota mudou",
        GateCode::VersionExhausted => "Versão da nota esgotada",
    }
}

fn escape(value: &str) -> String {
    value.replace('\\', "\\\\").replace('"', "\\\"")
}

fn pass_semantic(invoice_id: u64) -> String {
    format!(
        concat!(
            "{{\"id\":\"invoice.{}.status\",\"name\":\"Situação da nota\",\"nature\":\"status\",",
            "\"value\":\"Cancelamento autorizado\",\"lang\":\"pt-BR\",\"status\":\"saved\",",
            "\"alternative\":[{{\"media\":\"text\",\"kind\":\"description\",",
            "\"text\":\"A nota será cancelada e o estorno registrado\",\"lang\":\"pt-BR\"}}]}}"
        ),
        invoice_id,
    )
}

fn fail_semantic(code: GateCode) -> String {
    format!(
        concat!(
            "{{\"id\":\"invoice.gate.status\",\"name\":\"Resultado da verificação\",\"nature\":\"status\",",
            "\"value\":\"{}\",\"lang\":\"pt-BR\",\"status\":\"error\",",
            "\"alternative\":[{{\"media\":\"text\",\"kind\":\"description\",\"text\":\"{}\",\"lang\":\"pt-BR\"}}]}}"
        ),
        code_str(code),
        message(code),
    )
}
