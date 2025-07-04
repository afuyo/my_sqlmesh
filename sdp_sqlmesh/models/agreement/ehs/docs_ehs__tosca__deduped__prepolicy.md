Deduplication Assumptio
    We’ll dedupe by  policevariantident. In this case we want to get rid of the row with helarligialtprm = 1316,
    It seeems to be an erronus record and we use business rules uncovered during our event modeling sessions. Acording to the business rule:
    1. `HELÅRLIT-IAL-PRM` **Premium** must be computed as sum of `Policy_Level_Coverage_Net_Premium`(policenettobelob) **Premiums**.
    this record does not follow this rule and would create duplicate records in the mart.
    |forsident    |policevariantident  |ikraftdato|komplementerlobenr|tilgangtype|helarligialtprm|policenettobelob|t1_1                |kafka_offset|
    |-------------|--------------------|----------|------------------|-----------|---------------|----------------|--------------------|------------|
    |8567712324750|15911367107751525268|20180101  |991               |ÆNDR       |1316           |118             |20230205173830384204|14475024    |
    |8567712324750|15911367107751525268|20180101  |991               |ÆNDR       |1245           |644             |20230205174012791621|14475039    |
    |8567712324750|15911367107751525268|20180101  |991               |ÆNDR       |1245           |75              |20230205174012791621|14475039    |
    |8567712324750|15911367107751525268|20180101  |991               |ÆNDR       |1245           |77              |20230205174012791621|14475039    |
    |8567712324750|15911367107751525268|20180101  |991               |ÆNDR       |1245           |437             |20230205174012791621|14475039    |
    |8567712324750|15911367107751525268|20180101  |991               |ÆNDR       |1245           |12              |20230205174012791621|14475039    |
    2. Another example of deduplication:
    For policevariaantident 16042872219505276306, we keep only the moste recent record with ikraftdato 20240212075528035744 , the second record does not follow the business rule,
    sum of policenettobelob = 615, which is not equal to the sum of helarligialtprm = 1860.
    |policevariantident  |helarligialtprm|t1_1                |sum(policenettobelob)|
    |--------------------|---------------|--------------------|---------------------|
    |16042872219505276306|1245           |20240212075528035744|1245                 |
    |16042872219505276306|1860           |20240212075451463545|615                  |
    |16042872219505276306|521            |20240212075410618286|521                  |
   
