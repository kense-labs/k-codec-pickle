namespace codec_pickle_core;

import std;

fn is_supported_proto(ver: u8) -> bool {
    return ver >= 2 && ver <= 5;
}
