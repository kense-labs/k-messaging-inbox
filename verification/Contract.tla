---- MODULE Contract ----
\* sync: 6d00bd0d2ab9357384401a7a670d0a52899e090e
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@6d00bd0
\* anchor accepted: verification/model.k:5@6d00bd0
\* anchor post: verification/model.k:5@6d00bd0
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {5}
Observed == {5}
PostOK == {1,2,3,4,5,6}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@6d00bd0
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
