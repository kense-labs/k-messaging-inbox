namespace messaging_inbox_core;
import std;

inline fn hash_id(id: const u8[:]) -> u64 {
    var h: u64 = 1469598103934665603;
    for i in id.len { h = (h ^ (id[i] as u64)) * 1099511628211; }
    return h;
}
