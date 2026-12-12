import std;
import web_limits from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var n = 0;
    for left in 5 { for right in 5 { for budget in 9 { for fault in 4 {
        let a = "aaaa"[0..left]; let b = "bbbb"[0..right]; var wire = str("");
        if left > 0 { wire.append(str(left, "\r\n", a, "\r\n")); }
        if right > 0 { wire.append(str(right, "\r\n", b, "\r\n")); }
        let end = wire.len + 5; wire.append(if fault == 1 { "0\r\n\r" } else { if fault == 2 { "z\r\n\r\n" } else { "0\r\n\r\nNEXT" } });
        var offset = 99; var out = str("x");
        let rc = web_limits::enforce_limit(wire, if fault == 3 { 0 } else { -1 }, true, budget, out, offset);
        let ok = left + right <= budget && fault == 0;
        law(n, ok, rc == 0, if ok { out[..] == str("x", a, b) && offset == end } else { out[..] == "x" && offset == 99 }); n += 1;
    } } } }
}
