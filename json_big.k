namespace json_big;
import std;
import .internal.tree;
struct Number { start: i64, stop: i64, negative: bool, frac_digits: i64, exponent_at: i64 }
inline fn big_diagnostic(rc: i64) -> const u8[:] { return tree::message(rc); }
inline fn lexeme(src: const u8[:], num: Number) -> const u8[:] {
    if num.start < 0 || num.stop < num.start || num.stop > src.len { return ""; }
    return src[num.start..num.stop];
}
inline fn is_integer(num: Number) -> bool {
    return num.frac_digits == 0 && num.exponent_at == num.stop;
}
fn to_u64(src: const u8[:], num: Number, out: u64&) -> bool {
    if num.negative || !is_integer(num) || num.start < 0 || num.stop <= num.start || num.stop > src.len { return false; }
    var acc: u64 = 0;
    for i in num.start..num.stop {
        let c = src[i];
        if c < 48 || c > 57 { return false; }
        let d: u64 = c - 48;
        if acc > (18446744073709551615 - d) / 10 { return false; }
        acc = acc * 10 + d;
    }
    out = acc;
    return true;
}
fn to_i64(src: const u8[:], num: Number, out: i64&) -> bool {
    if !is_integer(num) || num.start < 0 || num.stop <= num.start || num.stop > src.len { return false; }
    var i = num.start;
    if num.negative { i += 1; }
    if i >= num.stop { return false; }
    let limit: u64 = if num.negative { 9223372036854775808 } else { 9223372036854775807 };
    var acc: u64 = 0;
    while i < num.stop {
        let c = src[i];
        if c < 48 || c > 57 { return false; }
        let d: u64 = c - 48;
        if acc > (limit - d) / 10 { return false; }
        acc = acc * 10 + d;
        i += 1;
    }
    if num.negative {
        if acc == 9223372036854775808 { out = -9223372036854775807 - 1; } else { out = -(acc as i64); }
    } else {
        out = acc as i64;
    }
    return true;
}
fn parse_exponent(src: const u8[:], num: Number, out: i64&) -> bool {
    if num.start < 0 || num.stop < num.start || num.stop > src.len { return false; }
    if num.exponent_at >= num.stop { out = 0; return true; }
    var i = num.exponent_at + 1;
    if i >= num.stop { return false; }
    var neg = false;
    if src[i] == 45 { neg = true; i += 1; }
    else if src[i] == 43 { i += 1; }
    if i >= num.stop { return false; }
    let limit: u64 = if neg { 9223372036854775808 } else { 9223372036854775807 };
    var acc: u64 = 0;
    while i < num.stop {
        let c = src[i];
        if c < 48 || c > 57 { return false; }
        let d: u64 = c - 48;
        if acc > (limit - d) / 10 { return false; }
        acc = acc * 10 + d;
        i += 1;
    }
    if neg {
        if acc == 9223372036854775808 { out = -9223372036854775807 - 1; } else { out = -(acc as i64); }
    } else {
        out = acc as i64;
    }
    return true;
}
// Return exact lexeme spans in document order. No numerical conversion occurs.
fn decode_exact(src: const u8[:], limit: i64, out: Number[>..]&, path: u8[>..]&, offset: i64&) -> i64 {
    var nodes: tree::Node[>..] = []; var keys = str(""); let rc = tree::parse(src, limit, nodes, keys, path, offset); if rc != 0 { return rc; }
    for n in nodes {
        if n.kind != 45 && !ascii::is_digit(n.kind) { continue; }
        var dot = -1; var exponent = n.stop;
        for i in n.start..n.stop { if src[i] == 46 { dot = i; } if src[i] == 69 || src[i] == 101 { exponent = i; break; } }
        out.push(Number { start: n.start, stop: n.stop, negative: n.kind == 45, frac_digits: if dot < 0 { 0 } else { exponent - dot - 1 }, exponent_at: exponent });
    }
    return 0;
}
