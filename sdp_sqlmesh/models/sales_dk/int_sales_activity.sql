MODEL (
  name sales_dk.int_sales_activity,
  kind VIEW
);

WITH sales_streams AS (
  SELECT
    @STAR(sdp.sales_dk.int_productagreement_abandoned_stream)
  FROM sdp.sales_dk.int_productagreement_abandoned_stream
  WHERE
    1 = 1
  UNION ALL
  SELECT
    @STAR(sdp.sales_dk.int_productagreement_offer_cancelled_stream)
  FROM sdp.sales_dk.int_productagreement_offer_cancelled_stream
  WHERE
    1 = 1
  UNION ALL
  SELECT
    @STAR(sdp.sales_dk.int_productagreement_offered_stream)
  FROM sdp.sales_dk.int_productagreement_offered_stream
  WHERE
    1 = 1
  UNION ALL
  SELECT
    @STAR(sdp.sales_dk.int_productagreement_policy_cancelled_stream)
  FROM sdp.sales_dk.int_productagreement_policy_cancelled_stream
  WHERE
    1 = 1
  UNION ALL
  SELECT
    @STAR(sdp.sales_dk.int_productagreement_quoted_stream)
  FROM sdp.sales_dk.int_productagreement_quoted_stream
  WHERE
    1 = 1
  UNION ALL
  SELECT
    @STAR(sdp.sales_dk.int_productagreement_rejected_stream)
  FROM sdp.sales_dk.int_productagreement_rejected_stream
  WHERE
    1 = 1
   UNION ALL
   SELECT
    @STAR(sdp.sales_dk.int_productagreement_winback_stream)
  FROM sdp.sales_dk.int_productagreement_winback_stream
  WHERE
    1 = 1
), final AS (
  SELECT
    *
  FROM sales_streams
  WHERE
    1 = 1
)
SELECT
  *
FROM final
