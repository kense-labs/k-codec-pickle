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

    // New APIs: is_unsafe_opcode, encode_none, encode_bool, encode_int (1 & 2 byte), encode_str
    assert(codec_pickle::is_unsafe_opcode(82) && !codec_pickle::is_unsafe_opcode(75));
    var b1: u8[>..] = [];
    assert(codec_pickle::encode_none(4, b1) && codec_pickle::parse_data(b1[..], v2) == 0 && v2.value_kind == 1);
    var b2: u8[>..] = [];
    assert(codec_pickle::encode_bool(4, true, b2) && codec_pickle::parse_data(b2[..], v2) == 0 && v2.value_kind == 2 && v2.int_val == 1);
    var b3: u8[>..] = [];
    assert(codec_pickle::encode_int(4, 1000, b3) && codec_pickle::parse_data(b3[..], v2) == 0 && v2.value_kind == 3 && v2.int_val == 1000);
    var b4: u8[>..] = [];
    assert(codec_pickle::encode_str(4, "kense", b4) && codec_pickle::parse_data(b4[..], v2) == 0 && v2.value_kind == 4 && v2.str_val[..] == "kense");
    print("E2E OK");
}
