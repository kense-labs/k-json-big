namespace json_big;
import std;
import .internal.tree;
struct Number { start: i64, stop: i64, negative: bool, frac_digits: i64, exponent_at: i64 }
inline fn big_diagnostic(rc: i64) -> const u8[:] { return tree::message(rc); }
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
