MODEL (
  name sales_dk.int_sales_activity2,
  kind VIEW
);

WITH sales_streams AS (
  SELECT
    @STAR(sales_dk.int__product_agreement__offered__stream)
  FROM sales_dk.int__product_agreement__offered__stream
  WHERE
    1 = 1
  UNION ALL
  SELECT
    @STAR(sales_dk.int__product_agreement__offer_cancelled__stream)
  FROM sales_dk.int__product_agreement__offer_cancelled__stream
  WHERE
    1 = 1
  UNION ALL
  SELECT
    @STAR(sales_dk.int__product_agreement__quoted__stream)
  FROM sales_dk.int__product_agreement__quoted__stream
  WHERE
    1 = 1
  UNION ALL
  SELECT
    @STAR(sales_dk.int__product_agreement__quote_abandoned__stream)
  FROM sales_dk.int__product_agreement__quote_abandoned__stream
  WHERE
    1 = 1
  UNION ALL
  SELECT
    @STAR(sales_dk.int__product_agreement__rejected__stream)
  FROM sales_dk.int__product_agreement__rejected__stream
  WHERE
    1 = 1
  UNION ALL
  SELECT
    @STAR(sales_dk.int__product_agreement__renewed__stream)
  FROM sales_dk.int__product_agreement__renewed__stream
  WHERE
    1 = 1
  UNION ALL
  SELECT
    @STAR(sales_dk.int__product_agreement__inforce__stream)
  FROM sales_dk.int__product_agreement__inforce__stream
  WHERE
    1 = 1
  UNION ALL
  SELECT
    @STAR(sales_dk.int__product_agreement__winback__stream)
  FROM sales_dk.int__product_agreement__winback__stream
  WHERE
    1 = 1
  UNION ALL
  SELECT
    @STAR(sales_dk.int__product_agreement__churned__stream)
  FROM sales_dk.int__product_agreement__churned__stream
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
