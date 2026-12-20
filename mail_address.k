namespace mail_address;
import std;
import .internal.mail_address_core;

struct AddressResult {
    ok:               bool = false,
    rc:               i64  = 0,
    has_display_name: bool = false,
    local_len:        i64  = 0,
    domain_len:       i64  = 0,
}

fn address_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "header_injection_or_empty_address"; }
    if rc == 2 { return "malformed_angle_brackets_or_at"; }
    if rc == 3 { return "invalid_local_part"; }
    if rc == 4 { return "invalid_domain_part"; }
    return "unknown_address_error";
}

fn parse_address(raw: const u8[:], addr_out: u8[>..]&) -> AddressResult {
    if raw.len == 0 || mail_address_core::has_crlf(raw) {
        return AddressResult { ok: false, rc: 1, .. };
    }
    var spec = raw;
    var has_name = false;
    var lt: i64 = -1;
    var gt: i64 = -1;
    for i in raw.len {
        if raw[i] == 60 { lt = i; }
        else if raw[i] == 62 { gt = i; }
    }
    if lt >= 0 || gt >= 0 {
        if lt < 0 || gt <= lt + 1 || gt != raw.len - 1 {
            return AddressResult { ok: false, rc: 2, .. };
        }
        has_name = lt > 0;
        spec = raw[lt + 1..gt];
    }
    var at: i64 = -1;
    for i in spec.len {
        if spec[i] == 64 {
            if at >= 0 { return AddressResult { ok: false, rc: 2, .. }; }
            at = i;
        }
    }
    if at <= 0 || at + 1 >= spec.len {
        return AddressResult { ok: false, rc: 2, .. };
    }
    let local = spec[..at];
    let dom = spec[at + 1..];
    if local.len == 0 || local.len > 64 || !mail_address_core::valid_local(local) {
        return AddressResult { ok: false, rc: 3, .. };
    }
    if !mail_address_core::valid_domain(dom) {
        return AddressResult { ok: false, rc: 4, .. };
    }
    addr_out.clear();
    addr_out.append(local);
    addr_out.push(64);
    for i in dom.len {
        var c = dom[i];
        if c >= 65 && c <= 90 { c += 32; }
        addr_out.push(c);
    }
    return AddressResult { ok: true, rc: 0, has_display_name: has_name, local_len: local.len, domain_len: dom.len };
}
