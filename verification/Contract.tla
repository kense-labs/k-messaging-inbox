---- MODULE Contract ----
\* sync: 6a554fe9ba78c46a215f062a08decac726495123
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@6a554fe
\* anchor accepted: verification/model.k:5@6a554fe
\* anchor post: verification/model.k:5@6a554fe
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {5}
Observed == {5}
PostOK == {1,2,3,4,5,6}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@6a554fe
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
