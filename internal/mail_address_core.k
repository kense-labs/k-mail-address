namespace mail_address_core;
import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn has_crlf(s: const u8[:]) -> bool {
    for i in s.len { if s[i] == 13 || s[i] == 10 || s[i] == 0 { return true; } }
    return false;
}

inline fn valid_local(s: const u8[:]) -> bool {
    if s.len == 0 || s[0] == 46 || s[s.len - 1] == 46 { return false; }
    var prev_dot = false;
    for i in s.len {
        let c = s[i];
        if c == 46 {
            if prev_dot { return false; }
            prev_dot = true;
        } else {
            prev_dot = false;
            let ok = (c >= 97 && c <= 122) || (c >= 65 && c <= 90) || (c >= 48 && c <= 57) || c == 43 || c == 45 || c == 95;
            if !ok { return false; }
        }
    }
    return true;
}

inline fn valid_domain(d: const u8[:]) -> bool {
    if d.len < 3 || d.len > 253 || d[0] == 46 || d[d.len - 1] == 46 { return false; }
    var dots: i64 = 0;
    var prev_dot = false;
    for i in d.len {
        let c = d[i];
        if c == 46 {
            if prev_dot { return false; }
            prev_dot = true;
            dots += 1;
        } else {
            prev_dot = false;
            let ok = (c >= 97 && c <= 122) || (c >= 65 && c <= 90) || (c >= 48 && c <= 57) || c == 45;
            if !ok { return false; }
        }
    }
    return dots >= 1;
}
