---- MODULE Contract ----
\* sync: 81b868c710513d0f6f84a9f821f7fed2161d56a8
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@81b868c
\* anchor accepted: verification/model.k:5@81b868c
\* anchor post: verification/model.k:5@81b868c
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {10,12,18,20,26,28,34,36,41}
Observed == {10,12,18,20,26,28,34,36,41}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@81b868c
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
