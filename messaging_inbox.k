namespace messaging_inbox;
import std;
import .internal.messaging_inbox_core;

struct InboxStore {
    ids:                u64[16] = [0; 16],
    count:              i64     = 0,
    capacity:           i64     = 16,
    duplicates_blocked: i64     = 0,
}

struct AcceptResult {
    ok:             bool = false,
    rc:             i64  = 0,
    should_process: bool = false,
    stored:         i64  = 0,
}

fn new_inbox(capacity: i64) -> InboxStore {
    var cap = if capacity < 1 { 1 } else if capacity > 16 { 16 } else { capacity };
    return InboxStore { capacity: cap, .. };
}

fn inbox_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "empty_message_id"; }
    if rc == 2 { return "duplicate_message_already_processed"; }
    if rc == 3 { return "inbox_dedup_store_full"; }
    return "unknown_inbox_error";
}

fn seed_seen(st: InboxStore&, msg_id: const u8[:]) {
    if st.count < st.capacity {
        st.ids[st.count] = messaging_inbox_core::hash_id(msg_id);
        st.count += 1;
    }
}

fn accept_once(st: InboxStore&, msg_id: const u8[:]) -> AcceptResult {
    if msg_id.len == 0 {
        return AcceptResult { ok: false, rc: 1, should_process: false, stored: st.count };
    }
    let mh = messaging_inbox_core::hash_id(msg_id);
    for i in st.count {
        if st.ids[i] == mh {
            st.duplicates_blocked += 1;
            return AcceptResult { ok: false, rc: 2, should_process: false, stored: st.count };
        }
    }
    if st.count >= st.capacity {
        return AcceptResult { ok: false, rc: 3, should_process: false, stored: st.count };
    }
    st.ids[(st.count) & 15] = mh;
    st.count += 1;
    return AcceptResult { ok: true, rc: 0, should_process: true, stored: st.count };
}
