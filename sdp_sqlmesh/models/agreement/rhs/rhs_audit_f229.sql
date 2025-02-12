/* name: audit_only_kafka_timestamp_diff.sql */ /* This audit verifies that for each (policevariantident, policedekningtype) */ /* group all rows are identical in every column except for the Kafka metadata. */ /* In other words, if duplicates exist, the only difference should be in kafka_timestamp */ /* (and any other Kafka metadata we choose to ignore). */
MODEL (
  name agreement.rhs_audit_f229,
  kind FULL,
  start '2021-01-01',
  cron '@daily'
);

WITH business_groups AS (
  SELECT
    policevariantident,
    policedekningtype,
    TO_HEX(
      MD5(
        TO_UTF8(
          (
            CONCAT_WS(
              '||',
              forsident,
              policevariantident,
              ikraftdato,
              komplementerlobenr,
              tilgangselskabkode,
              tilgangtype,
              gruppenr,
              helarligialtprm,
              afgangdato,
              afgangtype,
              afgangselskabkode,
              policebruttobelob /*  t1_1, */ /* t2, */,
              policenettobelob,
              policebelobtype,
              policekategoritype,
              bruttodaekningialtbeloeb,
              minimumprm
            ) /* operation */
          )
        )
      )
    ) AS business_hash, /* Build a hash over all columns we consider “business data” */
    COUNT(*) AS cnt
  FROM agreement.enr_POL_CS
  GROUP BY
    policevariantident,
    policedekningtype,
    TO_HEX(
      MD5(
        TO_UTF8(
          (
            CONCAT_WS(
              '||',
              forsident,
              policevariantident,
              ikraftdato,
              komplementerlobenr,
              tilgangselskabkode,
              tilgangtype,
              gruppenr,
              helarligialtprm,
              afgangdato,
              afgangtype,
              afgangselskabkode,
              policebruttobelob /* t1_1, */ /* - t2, */,
              policenettobelob,
              policebelobtype,
              policekategoritype,
              bruttodaekningialtbeloeb,
              minimumprm
            ) /* operation */
          )
        )
      )
    ) /* Notice that we group by the hash of the business attributes. */
), audit /* Now, for each (policevariantident, policedekningtype) we expect that */ /* all rows have the same business_hash. If more than one hash exists then */ /* there is a difference in some business attribute (i.e. not just kafka_timestamp). */ AS (
  SELECT
    policevariantident,
    policedekningtype,
    COUNT(DISTINCT business_hash) AS hash_count
  FROM business_groups
  GROUP BY
    policevariantident,
    policedekningtype
  HAVING
    COUNT(DISTINCT business_hash) > 1
)
SELECT
  * /*  COUNT(*) AS num_issues */
FROM audit
