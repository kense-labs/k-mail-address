import std;
import mail_address from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    // Test local part lengths 62..66
    for extra in 5 {
        let llen = 62 + extra;
        var addr: u8[>..] = [];
        for j in llen { addr.push(97); }
        addr.append("@k.io");
        var out = str("keep");
        let r = mail_address::parse_address(addr[..], out);
        let exp = llen <= 64;
        let post = if exp { r.rc == 0 && r.local_len == llen } else { r.rc == 3 && out[..] == "keep" };
        law(idx, exp, r.ok, post);
        idx += 1;
    }
    let cases = ["a@b.co", "Name <a@b.co>", "a..b@b.co", "a@nodot", "a@b.co\n", "a@b@c.co", ""];
    for ci in 7 {
        var out = str("keep");
        let r = mail_address::parse_address(cases[ci], out);
        let exp = ci < 2;
        let post = if exp { r.rc == 0 && out[..] == "a@b.co" } else { r.rc != 0 && out[..] == "keep" };
        law(idx, exp, r.ok, post);
        idx += 1;
    }
}
