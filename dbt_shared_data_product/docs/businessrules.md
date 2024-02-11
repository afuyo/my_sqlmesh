## A. Activity Rules
1.  An **Insurance Agreement** with `BEDA`(*Begæring dannet*) **Activity**  must have a  `BEGÆ`(Begæring) **Status**
2.  An **Insurance Agreement** with `TIDA`(Tilbud dannet) **Activity**  must also have a  `TILB`(Tilbud) **Status**
3.  An **Insurance Agreement** with `TSUA`(Tilbud slettet) **Activity**  must also have a  `TIDA`(Tilbud) **Activity**

## B. Premium Rules
1. `HELÅRLIT-IAL-PRM` **Premium** must be computed as sum of `Policy_Level_Coverage_Net_Premium` **Premiums**.

## C. Tegningsagentur rules
1. A **GroupMember** of typenname `Member of tegningsagentur number`(Tegningsagentur) must only have one **Party** associated with it.

