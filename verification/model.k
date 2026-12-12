import std;
import json_big from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let samples = ["0", "-0", "1.2300", "1e+50", "-2.3E-9", "18446744073709551616", "01", "1.", "-", "1e", "1e+", "NaN"]; let frac = [0, 0, 4, 0, 1, 0]; var k = 0;
    for i in samples.len { for depth in 5 { for limit in 5 {
        var s = str(""); var expected = str(""); for j in depth { s.push(91); if j <= limit { expected.append("/0"); } }
        s.append(samples[i]); for j in depth { s.push(93); }
        var nums: json_big::Number[>..] = []; var path = str(""); var off = 0; let rc = json_big::decode_exact(s, limit, nums, path, off);
        let want = i < 6 && depth <= limit; var ok = nums.len == 0;
        if depth > limit { ok = ok && rc == 2 && off == limit && path.len == 2 * limit; }
        else if want { ok = nums.len == 1 && nums[0].start == depth && nums[0].stop == depth + samples[i].len && nums[0].frac_digits == frac[i] && nums[0].negative == (i == 1 || i == 4) && path.len == 0; }
        else { ok = ok && rc == 1 && path[..] == expected[..]; }
        law(k, want, rc == 0, ok); k += 1;
    } } }
}
