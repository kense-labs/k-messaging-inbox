import std;
import messaging_inbox from "..";

fn main() {
    // 01: accept first delivery, block duplicate replay
    var ib = messaging_inbox::new_inbox(2);
    let r1 = messaging_inbox::accept_once(ib, "msg-001");
    assert(r1.ok && r1.should_process && r1.stored == 1);
    let e1 = messaging_inbox::accept_once(ib, "msg-001");
    assert(!e1.ok && !e1.should_process && e1.rc == 2 && messaging_inbox::inbox_diagnostic(e1.rc) == "duplicate_message_already_processed");
    assert(ib.duplicates_blocked == 1);

    // 02: diagnostics for empty id and full dedup table
    let e2 = messaging_inbox::accept_once(ib, "");
    assert(!e2.ok && e2.rc == 1 && messaging_inbox::inbox_diagnostic(e2.rc) == "empty_message_id");
    assert(messaging_inbox::accept_once(ib, "msg-002").ok);
    let e3 = messaging_inbox::accept_once(ib, "msg-003");
    assert(!e3.ok && e3.rc == 3 && messaging_inbox::inbox_diagnostic(e3.rc) == "inbox_dedup_store_full");

    // 03: isolated replay
    var ib2 = messaging_inbox::new_inbox(4);
    assert(messaging_inbox::accept_once(ib2, "msg-001").ok);
    // diagnostic coverage
    assert(messaging_inbox::inbox_diagnostic(0) == "ok");
    assert(messaging_inbox::inbox_diagnostic(1) == "empty_message_id");
    assert(messaging_inbox::inbox_diagnostic(2) == "duplicate_message_already_processed");
    assert(messaging_inbox::inbox_diagnostic(3) == "inbox_dedup_store_full");
    assert(messaging_inbox::inbox_diagnostic(99) == "unknown_inbox_error");
    assert(messaging_inbox::inbox_diagnostic(-1) == "unknown_inbox_error");
    print("E2E OK");
}
