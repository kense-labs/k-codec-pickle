import std;
import codec_pickle from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for proto in 1..6 {
        for op_kind in 4 {
            for has_stop in 2 {
                var buf: u8[>..] = [];
                buf.push(0x80);
                buf.push(proto as! u8);
                if op_kind == 0 {
                    buf.push(75);
                    buf.push(42);
                } else if op_kind == 1 {
                    buf.push(0x88);
                } else if op_kind == 2 {
                    buf.push(82); // REDUCE unsafe
                } else {
                    buf.push(99); // GLOBAL unsafe
                }
                if has_stop == 1 {
                    buf.push(46);
                }
                let expected = proto >= 2 && proto <= 5 && op_kind < 2 && has_stop == 1;
                var out = codec_pickle::PickleVal { .. };
                let rc = codec_pickle::parse_data(buf[..], out);
                let actual = rc == 0;
                let post = if expected {
                    out.proto == proto && out.value_kind > 0
                } else {
                    out.value_kind == 0 && rc != 0
                };
                law(idx, expected, actual, post);
                idx += 1;
            }
        }
    }
    var e1: u8[>..] = [];
    var e2: u8[>..] = [];
    var e3: u8[>..] = [];
    var e4: u8[>..] = [];
    let ok1 = codec_pickle::encode_none(4, e1);
    let ok2 = codec_pickle::encode_bool(4, true, e2);
    let ok3 = codec_pickle::encode_int(4, 1000, e3);
    let ok4 = codec_pickle::encode_str(4, "kense", e4);
    var v1 = codec_pickle::PickleVal { .. };
    var v2 = codec_pickle::PickleVal { .. };
    var v3 = codec_pickle::PickleVal { .. };
    var v4 = codec_pickle::PickleVal { .. };
    let r1 = codec_pickle::parse_data(e1[..], v1);
    let r2 = codec_pickle::parse_data(e2[..], v2);
    let r3 = codec_pickle::parse_data(e3[..], v3);
    let r4 = codec_pickle::parse_data(e4[..], v4);
    law(idx, true, ok1 && ok2 && ok3 && ok4 && r1 == 0 && r2 == 0 && r3 == 0 && r4 == 0, v1.value_kind == 1 && v2.int_val == 1 && v3.int_val == 1000 && v4.str_val[..] == "kense" && codec_pickle::is_unsafe_opcode(82));
}
