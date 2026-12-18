//! Núcleo verificado do gate de cancelamento.
//!
//! O contrato público é `cancel_gate`: ele decide sem I/O e sem estado mutável.
//! A superfície ergonômica (CLI, JSON, `SemanticNode`) vive no crate `gate-cli`,
//! fora da fronteira verificada.

use vstd::prelude::*;

verus! {

pub const MAX_REASON: usize = 200;

#[derive(Clone, Copy, PartialEq, Eq)]
pub enum Role {
    Clerk,
    Admin,
    Viewer,
}

#[derive(Clone, Copy, PartialEq, Eq)]
pub enum InvoiceStatus {
    Open,
    Paid,
    Cancelled,
}

#[derive(Clone, Copy)]
pub struct Actor {
    pub id: u64,
    pub role: Role,
}

#[derive(Clone, Copy)]
pub struct Invoice {
    pub id: u64,
    pub status: InvoiceStatus,
    pub version: u64,
}

#[derive(Clone, Copy)]
pub struct CancelRequest {
    pub invoice_id: u64,
    pub expected_version: u64,
    pub reason_len: usize,
    pub actor: Actor,
}

#[derive(Clone, Copy, PartialEq, Eq)]
pub enum GateCode {
    NotFound,
    AlreadyCancelled,
    ReasonEmpty,
    ReasonTooLong,
    Unauthorized,
    VersionMismatch,
    VersionExhausted,
}

#[derive(Clone, Copy, PartialEq, Eq)]
pub enum Field {
    Invoice,
    Version,
    Reason,
    Actor,
}

#[derive(Clone, Copy, PartialEq, Eq)]
pub enum Hint {
    ChooseAnotherInvoice,
    ProvideReason,
    RequestAccess,
    RefreshVersion,
    NoRetry,
}

#[derive(Clone, Copy)]
pub struct GateFailure {
    pub code: GateCode,
    pub field: Field,
    pub hint: Hint,
    pub retryable: bool,
}

#[derive(Clone, Copy, PartialEq, Eq)]
pub enum Effect {
    None,
    Read,
    Write,
    Consequential,
}

#[derive(Clone, Copy)]
pub struct CancelPlan {
    pub invoice_id: u64,
    pub new_version: u64,
    pub effect: Effect,
}

#[derive(Clone, Copy)]
pub enum Verdict {
    Pass(CancelPlan),
    Fail(GateFailure),
}

pub open spec fn authorized(role: Role) -> bool {
    match role {
        Role::Clerk => true,
        Role::Admin => true,
        Role::Viewer => false,
    }
}

pub open spec fn is_pass(v: Verdict) -> bool {
    match v {
        Verdict::Pass(_) => true,
        Verdict::Fail(_) => false,
    }
}

pub open spec fn fail_code(v: Verdict) -> Option<GateCode> {
    match v {
        Verdict::Pass(_) => None,
        Verdict::Fail(f) => Some(f.code),
    }
}

pub open spec fn pass_plan(v: Verdict) -> CancelPlan
    recommends is_pass(v),
{
    match v {
        Verdict::Pass(p) => p,
        Verdict::Fail(_) => arbitrary(),
    }
}

pub open spec fn gate_spec(inv: Option<Invoice>, req: CancelRequest) -> Verdict {
    match inv {
        None => Verdict::Fail(GateFailure {
            code: GateCode::NotFound,
            field: Field::Invoice,
            hint: Hint::ChooseAnotherInvoice,
            retryable: false,
        }),
        Some(i) => {
            if i.status == InvoiceStatus::Cancelled {
                Verdict::Fail(GateFailure {
                    code: GateCode::AlreadyCancelled,
                    field: Field::Invoice,
                    hint: Hint::ChooseAnotherInvoice,
                    retryable: false,
                })
            } else if req.reason_len == 0 {
                Verdict::Fail(GateFailure {
                    code: GateCode::ReasonEmpty,
                    field: Field::Reason,
                    hint: Hint::ProvideReason,
                    retryable: true,
                })
            } else if req.reason_len > MAX_REASON {
                Verdict::Fail(GateFailure {
                    code: GateCode::ReasonTooLong,
                    field: Field::Reason,
                    hint: Hint::ProvideReason,
                    retryable: true,
                })
            } else if !authorized(req.actor.role) {
                Verdict::Fail(GateFailure {
                    code: GateCode::Unauthorized,
                    field: Field::Actor,
                    hint: Hint::RequestAccess,
                    retryable: false,
                })
            } else if req.expected_version != i.version {
                Verdict::Fail(GateFailure {
                    code: GateCode::VersionMismatch,
                    field: Field::Version,
                    hint: Hint::RefreshVersion,
                    retryable: true,
                })
            } else if i.version == u64::MAX {
                Verdict::Fail(GateFailure {
                    code: GateCode::VersionExhausted,
                    field: Field::Version,
                    hint: Hint::NoRetry,
                    retryable: false,
                })
            } else {
                Verdict::Pass(CancelPlan {
                    invoice_id: i.id,
                    new_version: (i.version + 1) as u64,
                    effect: Effect::Consequential,
                })
            }
        },
    }
}

fn authorized_exec(role: Role) -> (b: bool)
    ensures b == authorized(role),
{
    match role {
        Role::Clerk => true,
        Role::Admin => true,
        Role::Viewer => false,
    }
}

pub fn cancel_gate(inv: Option<Invoice>, req: CancelRequest) -> (v: Verdict)
    ensures
        v == gate_spec(inv, req),
        is_pass(v) ==> inv.is_some(),
        is_pass(v) ==> inv->Some_0.status != InvoiceStatus::Cancelled,
        is_pass(v) ==> req.expected_version == inv->Some_0.version,
        is_pass(v) ==> authorized(req.actor.role),
        is_pass(v) ==> 0 < req.reason_len <= MAX_REASON,
        is_pass(v) ==> pass_plan(v).new_version == inv->Some_0.version + 1,
        is_pass(v) ==> pass_plan(v).effect == Effect::Consequential,
        inv.is_some() && inv->Some_0.status == InvoiceStatus::Cancelled
            ==> fail_code(v) == Some(GateCode::AlreadyCancelled),
{
    let i = match inv {
        None => {
            return Verdict::Fail(GateFailure {
                code: GateCode::NotFound,
                field: Field::Invoice,
                hint: Hint::ChooseAnotherInvoice,
                retryable: false,
            });
        },
        Some(i) => i,
    };
    assert(inv == Some(i));

    if matches!(i.status, InvoiceStatus::Cancelled) {
        assert(i.status == InvoiceStatus::Cancelled);
        return Verdict::Fail(GateFailure {
            code: GateCode::AlreadyCancelled,
            field: Field::Invoice,
            hint: Hint::ChooseAnotherInvoice,
            retryable: false,
        });
    }
    if req.reason_len == 0 {
        return Verdict::Fail(GateFailure {
            code: GateCode::ReasonEmpty,
            field: Field::Reason,
            hint: Hint::ProvideReason,
            retryable: true,
        });
    }
    if req.reason_len > MAX_REASON {
        assert(req.reason_len > 0);
        return Verdict::Fail(GateFailure {
            code: GateCode::ReasonTooLong,
            field: Field::Reason,
            hint: Hint::ProvideReason,
            retryable: true,
        });
    }
    if !authorized_exec(req.actor.role) {
        return Verdict::Fail(GateFailure {
            code: GateCode::Unauthorized,
            field: Field::Actor,
            hint: Hint::RequestAccess,
            retryable: false,
        });
    }
    if req.expected_version != i.version {
        return Verdict::Fail(GateFailure {
            code: GateCode::VersionMismatch,
            field: Field::Version,
            hint: Hint::RefreshVersion,
            retryable: true,
        });
    }
    if i.version == u64::MAX {
        return Verdict::Fail(GateFailure {
            code: GateCode::VersionExhausted,
            field: Field::Version,
            hint: Hint::NoRetry,
            retryable: false,
        });
    }

    Verdict::Pass(CancelPlan {
        invoice_id: i.id,
        new_version: i.version + 1,
        effect: Effect::Consequential,
    })
}

pub proof fn lemma_pass_has_invoice(inv: Option<Invoice>, req: CancelRequest)
    requires is_pass(gate_spec(inv, req)),
    ensures inv.is_some(),
{
}

pub proof fn lemma_pass_authorized(inv: Option<Invoice>, req: CancelRequest)
    requires is_pass(gate_spec(inv, req)),
    ensures authorized(req.actor.role),
{
}

pub proof fn lemma_cancelled_never_passes(inv: Invoice, req: CancelRequest)
    requires inv.status == InvoiceStatus::Cancelled,
    ensures fail_code(gate_spec(Some(inv), req)) == Some(GateCode::AlreadyCancelled),
{
}

}
