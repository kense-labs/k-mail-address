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

inline fn address_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "header_injection_or_empty_address"; }
    if rc == 2 { return "malformed_angle_brackets_or_at"; }
    if rc == 3 { return "invalid_local_part"; }
    if rc == 4 { return "invalid_domain_part"; }
    return "unknown_address_error";
}

inline fn parse_address(raw: const u8[:], addr_out: u8[>..]&) -> AddressResult {
    if raw.len == 0 || mail_address_core::has_crlf(raw) {
        return AddressResult { ok: false, rc: 1, .. };
    }
    var spec = raw;
    var has_name = false;
    var lt: i64 = -1;
    var gt: i64 = -1;
    for i in raw.len {
        let b = raw[i];
        if b == 60 { lt = i; }
        else if b == 62 { gt = i; }
    }
    if lt >= 0 || gt >= 0 {
        if lt < 0 || gt <= lt + 1 || gt != raw.len - 1 {
            return AddressResult { ok: false, rc: 2, .. };
        }
        has_name = lt > 0;
        spec = mail_address_core::_k_sub(raw[..], lt + 1, gt);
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
    let local = mail_address_core::_k_sub(spec, 0, at);
    let dom = mail_address_core::_k_sub(spec, at + 1, spec.len);
    if local.len == 0 || local.len > 64 || !mail_address_core::valid_local(local) {
        return AddressResult { ok: false, rc: 3, .. };
    }
    if !mail_address_core::valid_domain(dom) {
        return AddressResult { ok: false, rc: 4, .. };
    }
    addr_out.clear();
    var buf: u8[320] = [0; 320];
    let llen = local.len; let dlen = dom.len;
    let total = llen + 1 + dlen;
    let dst = buf[0..total];
    for i in llen { dst[i] = local[i]; }
    dst[llen] = 64;
    let ddst = dst[llen + 1..total];
    for i in dlen {
        let c = dom[i];
        ddst[i] = if c >= 65 && c <= 90 { c + 32 } else { c };
    }
    addr_out.append(dst);
    return AddressResult { ok: true, rc: 0, has_display_name: has_name, local_len: llen, domain_len: dlen };
}
