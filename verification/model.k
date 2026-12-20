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
}
