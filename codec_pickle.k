namespace codec_pickle;

import std;
import .internal.codec_pickle_core;

// value_kind: 1=None 2=Bool 3=Int 4=Str
struct PickleVal {
    proto:      i64      = 0,
    value_kind: i64      = 0,
    int_val:    i64      = 0,
    str_val:    u8[..63] = "",
}

inline fn pickle_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_protocol"; }
    if rc == 2 { return "unsafe_opcode_blocked"; }
    if rc == 3 { return "missing_stop_opcode"; }
    return "truncated_or_unknown_opcode";
}

fn parse_data(buf: const u8[:], out: PickleVal&) -> i64 {
    var next = PickleVal { .. };
    if buf.len < 3 || buf[0] != 0x80 {
        return 1;
    }
    if !codec_pickle_core::is_supported_proto(buf[1]) {
        return 1;
    }
    next.proto = buf[1];
    var p: i64 = 2;
    var stopped = false;
    while p < buf.len {
        let op = buf[p];
        p += 1;
        // Block REDUCE ('R'=82), GLOBAL ('c'=99), STACK_GLOBAL (0x93=147)
        if op == 82 || op == 99 || op == 147 {
            return 2;
        }
        if op == 46 {
            // STOP '.'
            stopped = true;
            break;
        } else if op == 78 {
            // NONE 'N'
            next.value_kind = 1;
        } else if op == 0x88 {
            next.value_kind = 2;
            next.int_val = 1;
        } else if op == 0x89 {
            next.value_kind = 2;
            next.int_val = 0;
        } else if op == 75 {
            // BININT1 'K'
            if p >= buf.len { return 4; }
            next.value_kind = 3;
            next.int_val = buf[p];
            p += 1;
        } else if op == 0x8c {
            // SHORT_BINUNICODE
            if p >= buf.len { return 4; }
            let n = buf[p] as i64;
            p += 1;
            if n > 63 || p + n > buf.len { return 4; }
            next.value_kind = 4;
            next.str_val = codec_pickle_core::_k_sub(buf[..], p, p + n);
            p += n;
        } else {
            return 4;
        }
    }
    if !stopped || next.value_kind == 0 {
        return 3;
    }
    out = next;
    return 0;
}
