import std;
import json_big from "..";
fn main() {
    let src = "{\"中\":[null,9007199254740993,-0.0012300E+99999999999999999999,\"1\"]}";
    var numbers: json_big::Number[>..] = []; var p = str(""); var off = 0;
    assert(json_big::decode_exact(src, 2, numbers, p, off) == 0 && numbers.len == 2 && src[numbers[0].start..numbers[0].stop] == "9007199254740993");
    assert(numbers[1].negative && numbers[1].frac_digits == 7 && src[numbers[1].exponent_at] == 69);
    assert(json_big::big_diagnostic(json_big::decode_exact("{\"a/~\":[[]]}", 2, numbers, p, off)) == "depth limit" && p[..] == "/a~1~0/0" && numbers.len == 2);
    assert(json_big::decode_exact("{\"x\":1,\"\\u0078\":2}", 4, numbers, p, off) == 3 && p[..] == "/x");
    assert(json_big::decode_exact("[\"\\ud800\"]", 3, numbers, p, off) == 4 && p[..] == "/0");
    var other: json_big::Number[>..] = []; assert(json_big::decode_exact(src, 2, other, p, off) == 0 && other[0].start == numbers[0].start && p.len == 0);
    for invalid in ["[1,]", "{\"x\":true,}", "[1 false]", "[\"\\u12\"]", "[\"\xff\"]", "true false", "+1", ".5", "null\x00"] { var path = str(""); assert(json_big::decode_exact(invalid, 4, other, path, off) != 0 && other.len == 2); }
    var deep = str(""); for j in 129 { deep.push(91); } for j in 129 { deep.push(93); } assert(json_big::decode_exact(deep, 128, other, p, off) == 2 && off == 128 && p.len == 256);
    assert(json_big::decode_exact("{\"😀\":42}", 2, other, p, off) == 0);
    assert(json_big::lexeme(src, numbers[0]) == "9007199254740993");
    assert(json_big::is_integer(numbers[0]) && !json_big::is_integer(numbers[1]));
    var iv: i64 = 0; var uv: u64 = 0; var ev: i64 = 0;
    assert(json_big::to_i64(src, numbers[0], iv) && iv == 9007199254740993);
    assert(json_big::to_u64(src, numbers[0], uv) && uv == 9007199254740993);
    assert(!json_big::to_i64(src, numbers[1], iv) && !json_big::to_u64(src, numbers[1], uv));
    assert(json_big::parse_exponent(src, numbers[0], ev) && ev == 0);
    assert(!json_big::parse_exponent(src, numbers[1], ev));
    var big_nums: json_big::Number[>..] = [];
    let edge_src = "[-9223372036854775808,18446744073709551615,18446744073709551616,-0,1.5e-12]";
    assert(json_big::decode_exact(edge_src, 4, big_nums, p, off) == 0 && big_nums.len == 5);
    assert(json_big::to_i64(edge_src, big_nums[0], iv) && iv == -9223372036854775807 - 1);
    assert(!json_big::to_u64(edge_src, big_nums[0], uv));
    assert(!json_big::to_i64(edge_src, big_nums[1], iv) && json_big::to_u64(edge_src, big_nums[1], uv) && uv == 18446744073709551615);
    assert(!json_big::to_i64(edge_src, big_nums[2], iv) && !json_big::to_u64(edge_src, big_nums[2], uv));
    assert(json_big::to_i64(edge_src, big_nums[3], iv) && iv == 0 && !json_big::to_u64(edge_src, big_nums[3], uv));
    assert(json_big::parse_exponent(edge_src, big_nums[4], ev) && ev == -12);
    print("E2E OK");
}
