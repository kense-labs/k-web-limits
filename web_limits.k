namespace web_limits;
import std;
fn limits_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; } if rc == 413 { return "payload too large"; } if rc == 1 { return "need more bytes"; } return "invalid framing";
}
// Pass bytes beginning after the header terminator. On success consumed excludes the next message.
// Use -1 for absent Content-Length. The caller must reject duplicate or unsupported transfer codings.
fn enforce_limit(wire: const u8[:], length: i64, chunked: bool, limit: i64, out: u8[>..]&, consumed: i64&) -> i64 {
    if length < -1 || limit < 0 || limit > 67108864 || (chunked && length != -1) { return 400; }
    if !chunked {
        let n = if length < 0 { 0 } else { length };
        if n > limit { return 413; } if n > wire.len { return 1; }
        var payload = str(wire[0..n]); out.append(payload); consumed = n; return 0;
    }
    var pos = 0; var buf = str(""); var chunks = 0;
    loop {
        var size = 0; var digits = 0;
        while pos < wire.len && wire[pos] != 13 {
            let d = ascii::hex_value(wire[pos]); if d < 0 || digits >= 16 { return 400; }
            if size > (9223372036854775807 - d) / 16 { return 400; }
            size = size * 16 + d; digits += 1; pos += 1;
        }
        if pos == wire.len { return 1; } if digits == 0 { return 400; }
        if pos + 1 == wire.len { return 1; } if wire[pos + 1] != 10 { return 400; } pos += 2;
        if size > limit - buf.len { return 413; }
        if size > wire.len - pos { return 1; }
        let end = pos + size;
        if end == wire.len { return 1; } if wire[end] != 13 { return 400; }
        if end + 1 == wire.len { return 1; } if wire[end + 1] != 10 { return 400; }
        if size == 0 { out.append(buf); consumed = end + 2; return 0; }
        if chunks >= 4096 { return 413; }
        buf.append(wire[pos..end]); pos = end + 2; chunks += 1;
    }
}
