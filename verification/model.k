import std;
import messaging_inbox from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let ids = ["m1", "m2", ""];
    for cap in 1..3 {
        for ii in 3 {
            var ib = messaging_inbox::new_inbox(cap);
            messaging_inbox::seed_seen(ib, "m1");
            let r = messaging_inbox::accept_once(ib, ids[ii]);
            let exp = ii == 1 && cap >= 2;
            let post = if exp {
                r.rc == 0 && r.should_process && ib.count == 2
            } else {
                r.rc != 0 && !r.should_process && ib.count == 1
            };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
