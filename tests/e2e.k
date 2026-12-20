import std;
import mail_address from "..";

fn main() {
    // 01: display name angle-addr & bare address with domain lowercasing
    var out: u8[>..] = [];
    let r1 = mail_address::parse_address("Alice Lin <alice+tag@Kense.DEV>", out);
    assert(r1.ok && r1.has_display_name && out[..] == "alice+tag@kense.dev");
    let r2 = mail_address::parse_address("bob.1@sub.k.io", out);
    assert(r2.ok && !r2.has_display_name && out[..] == "bob.1@sub.k.io");

    // 02: diagnostics for CRLF injection, double dot, missing domain dot
    var keep = str("keep");
    let e1 = mail_address::parse_address("a@b.io\r\nBcc: evil@x.io", keep);
    assert(!e1.ok && e1.rc == 1 && mail_address::address_diagnostic(e1.rc) == "header_injection_or_empty_address" && keep[..] == "keep");
    let e2 = mail_address::parse_address("a..b@k.io", keep);
    assert(!e2.ok && e2.rc == 3 && mail_address::address_diagnostic(e2.rc) == "invalid_local_part");
    let e3 = mail_address::parse_address("a@localhost", keep);
    assert(!e3.ok && e3.rc == 4 && mail_address::address_diagnostic(e3.rc) == "invalid_domain_part");

    // 03: isolated replay
    let r3 = mail_address::parse_address("<ops@k.io>", out);
    assert(r3.ok && !r3.has_display_name && out[..] == "ops@k.io");
    // diagnostic coverage
    assert(mail_address::address_diagnostic(0) == "ok");
    assert(mail_address::address_diagnostic(1) == "header_injection_or_empty_address");
    assert(mail_address::address_diagnostic(2) == "malformed_angle_brackets_or_at");
    assert(mail_address::address_diagnostic(3) == "invalid_local_part");
    assert(mail_address::address_diagnostic(4) == "invalid_domain_part");
    assert(mail_address::address_diagnostic(99) == "unknown_address_error");
    assert(mail_address::address_diagnostic(-1) == "unknown_address_error");
    // edge coverage
    let e4 = mail_address::parse_address("Alice <a@k.io> extra", keep);
    assert(!e4.ok && e4.rc == 2 && mail_address::address_diagnostic(e4.rc) == "malformed_angle_brackets_or_at");
    let e5 = mail_address::parse_address("noatsign", keep);
    assert(!e5.ok && e5.rc == 2);
    print("E2E OK");
}
