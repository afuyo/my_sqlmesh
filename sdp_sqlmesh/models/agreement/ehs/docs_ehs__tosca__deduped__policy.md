Deduplication Assumption
We'll dedupe by the composite key policevariantident + policedekningtype (i.e. insurance agreement number+coverage type),
and for each group we keep the record with the latest t1_1.
In practice, when the newest record’s policedekningtype is POLICY_H, that version wins.
|forsident    |policevariantident  |ikraftdato|komplementerlobenr|helarligialtprm|policedekningtype|insuranceagreement_typename|t1_1                |kafka_timestamp|
|-------------|--------------------|----------|------------------|---------------|-----------------|---------------------------|--------------------|---------------|
|8566001715908|15708320786627605908|20190801  |992               |1507           |NUST             |POLICY_H                   |20241027050516778452|1730005516837  |
|8566001715908|15708320786627605908|20190801  |992               |1507           |NUST             |POLICY                     |20210712211116864555|1713358484264  |
