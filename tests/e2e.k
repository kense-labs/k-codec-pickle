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

    // Invalid protocol, NEWTRUE/NEWFALSE, unknown opcode & diagnostics
    let short_p: u8[2] = [0x80, 4];
    assert(codec_pickle::parse_data(short_p, v2) == 1);
    let bad_p: u8[3] = [0x80, 9, 46];
    assert(codec_pickle::parse_data(bad_p, v2) == 1);
    let b_true: u8[4] = [0x80, 4, 0x88, 46];
    assert(codec_pickle::parse_data(b_true, v2) == 0 && v2.value_kind == 2 && v2.int_val == 1);
    let b_false: u8[4] = [0x80, 4, 0x89, 46];
    assert(codec_pickle::parse_data(b_false, v2) == 0 && v2.value_kind == 2 && v2.int_val == 0);
    let unk_op: u8[4] = [0x80, 4, 0xff, 46];
    assert(codec_pickle::parse_data(unk_op, v2) == 4);
    assert(codec_pickle::pickle_diagnostic(3) == "missing_stop_opcode");
    assert(codec_pickle::pickle_diagnostic(4) == "truncated_or_unknown_opcode");
    print("E2E OK");
}
