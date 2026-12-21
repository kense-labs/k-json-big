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
        else if want {
            var iv: i64 = 0; var uv: u64 = 0; var ev: i64 = 0;
            ok = nums.len == 1 && nums[0].start == depth && nums[0].stop == depth + samples[i].len && nums[0].frac_digits == frac[i] && nums[0].negative == (i == 1 || i == 4) && path.len == 0;
            ok = ok && json_big::lexeme(s, nums[0]) == samples[i];
            if i == 0 { ok = ok && json_big::is_integer(nums[0]) && json_big::to_i64(s, nums[0], iv) && iv == 0 && json_big::to_u64(s, nums[0], uv) && uv == 0 && json_big::parse_exponent(s, nums[0], ev) && ev == 0; }
            else if i == 1 { ok = ok && json_big::is_integer(nums[0]) && json_big::to_i64(s, nums[0], iv) && iv == 0 && !json_big::to_u64(s, nums[0], uv); }
            else if i == 3 { ok = ok && !json_big::is_integer(nums[0]) && json_big::parse_exponent(s, nums[0], ev) && ev == 50; }
            else if i == 4 { ok = ok && !json_big::is_integer(nums[0]) && json_big::parse_exponent(s, nums[0], ev) && ev == -9; }
            else if i == 5 { ok = ok && json_big::is_integer(nums[0]) && !json_big::to_i64(s, nums[0], iv) && !json_big::to_u64(s, nums[0], uv); }
        }
        else { ok = ok && rc == 1 && path[..] == expected[..]; }
        law(k, want, rc == 0, ok); k += 1;
    } } }
}
