AUDIT (
  name assert_at_most_one_current_agreement_status_change_activity,
  blocking FALSE
);

/* 'This audit ensures that for each (agreement_status_change_activity__vaid, */ /* agreement_status_change_activity__aktivitettype) pair, there is at most one record marked as the current activity.' */
SELECT
  agreement_status_change_activity__vaid,
  agreement_status_change_activity__aktivitettype,
  COUNT(*)
FROM agreement.bag__tosca__agreement_status_change_activity
WHERE
  1 = 1 AND agreement_status_change_activity__is_current_record
GROUP BY
  1,
  2
HAVING
  COUNT(*) > 1
