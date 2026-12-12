import std;
import web_limits from "..";
fn main() {
    let body = "2\r\na\0\r\n3\r\nbcd\r\n0\r\n\r\n";
    let wire = str(body, "GET /next HTTP/1.1\r\n\r\n");
    var out = str("!"); var consumed = 77;
    for i in body.len { assert(web_limits::enforce_limit(body[0..i], -1, true, 5, out, consumed) == 1 && out[..] == "!" && consumed == 77); }
    assert(web_limits::enforce_limit(wire, -1, true, 4, out, consumed) == 413 && consumed == 77);
    assert(web_limits::enforce_limit(wire, 5, true, 5, out, consumed) == 400 && out[..] == "!");
    assert(web_limits::enforce_limit(wire, -1, true, 5, out, consumed) == 0 && out[..] == "!a\0bcd" && wire[consumed..] == "GET /next HTTP/1.1\r\n\r\n");
    assert(web_limits::enforce_limit("FFFFFFFFFFFFFFFF\r\n", -1, true, 10, out, consumed) == 400);
    assert(web_limits::enforce_limit("0\r\nTrailer: x\r\n\r\n", -1, true, 10, out, consumed) == 400);
    assert(web_limits::enforce_limit("abcNEXT", 3, false, 3, out, consumed) == 0 && consumed == 3 && ends_with(out, "abc"));
    print("E2E OK");
}
