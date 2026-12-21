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

inline fn is_unsafe_opcode(op: u8) -> bool {
    return op == 82 || op == 99 || op == 147;
}

inline fn parse_data(buf: const u8[:], out: PickleVal&) -> i64 {
    if buf.len < 3 || buf[0] != 0x80 {
        return 1;
    }
    if !codec_pickle_core::is_supported_proto(buf[1]) {
        return 1;
    }
    var next = PickleVal { .. };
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
        } else if op == 77 {
            // BININT2 'M'
            if p + 2 > buf.len { return 4; }
            next.value_kind = 3;
            next.int_val = buf[p] | ((buf[p + 1] as i64) << 8);
            p += 2;
        } else if op == 0x8c {
            // SHORT_BINUNICODE
            if p >= buf.len { return 4; }
            let n = buf[p] as i64;
            p += 1;
            if n > 63 || p + n > buf.len { return 4; }
            next.value_kind = 4;
            next.str_val = buf[p..p + n];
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

inline fn encode_none(proto: i64, out: u8[>..]&) -> bool {
    if proto < 2 || proto > 5 { return false; }
    out.push(0x80);
    out.push(proto as u8);
    out.push(78);
    out.push(46);
    return true;
}

inline fn encode_bool(proto: i64, val: bool, out: u8[>..]&) -> bool {
    if proto < 2 || proto > 5 { return false; }
    out.push(0x80);
    out.push(proto as u8);
    out.push(if val { 0x88 } else { 0x89 });
    out.push(46);
    return true;
}

inline fn encode_int(proto: i64, val: i64, out: u8[>..]&) -> bool {
    if proto < 2 || proto > 5 || val < 0 || val > 65535 { return false; }
    out.push(0x80);
    out.push(proto as u8);
    if val <= 255 {
        out.push(75);
        out.push(val as u8);
    } else {
        out.push(77);
        out.push((val & 0xff) as u8);
        out.push(((val >> 8) & 0xff) as u8);
    }
    out.push(46);
    return true;
}

inline fn encode_str(proto: i64, s: const u8[:], out: u8[>..]&) -> bool {
    if proto < 2 || proto > 5 || s.len < 0 || s.len > 63 { return false; }
    out.push(0x80);
    out.push(proto as u8);
    out.push(0x8c);
    out.push(s.len as u8);
    for i in s.len {
        out.push(s[i]);
    }
    out.push(46);
    return true;
}
