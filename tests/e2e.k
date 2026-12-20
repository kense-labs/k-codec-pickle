import std;
import codec_pickle from "..";

fn main() {
    var v = codec_pickle::PickleVal { .. };
    // PROTO 4, SHORT_BINUNICODE 2 "hi", STOP
    let good: u8[7] = [0x80, 4, 0x8c, 2, 104, 105, 46];
    assert(codec_pickle::parse_data(good, v) == 0 && v.proto == 4 && v.value_kind == 4 && v.str_val[..] == "hi");

    // Unsafe REDUCE ('R'=82) blocked even before STOP
    let evil: u8[5] = [0x80, 4, 75, 1, 82];
    let rc_e = codec_pickle::parse_data(evil, v);
    assert(rc_e == 2 && codec_pickle::pickle_diagnostic(rc_e) == "unsafe_opcode_blocked");
    assert(v.str_val[..] == "hi");

    // Missing STOP rejected
    var v2 = codec_pickle::PickleVal { .. };
    let nostop: u8[4] = [0x80, 4, 75, 9];
    assert(codec_pickle::parse_data(nostop, v2) == 3);
    print("E2E OK");
}
