---- MODULE Contract ----
\* sync: 25aba01322e67ad1f5f31ab38f63a4049a9a6fc4
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@25aba01
\* anchor accepted: verification/model.k:5@25aba01
\* anchor post: verification/model.k:5@25aba01
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,2,3,6,7}
Observed == {1,2,3,6,7}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@25aba01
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
