CREATE OR REPLACE TABLE `projectkimiafarma-479816.kf_analysis_full.tabel_analisa` AS
WITH main AS (
    SELECT
      t.transaction_id,
      t.date,
      t.branch_id,
      c.branch_name,
      c.kota,
      c.provinsi,
      c.rating AS rating_cabang,
      t.customer_name,
      t.product_id,
      p.product_name,
      p.price AS actual_price,
      t.discount_percentage,

      CASE
        WHEN p.price <= 50000 THEN 0.10
        WHEN p.price > 50000 AND p.price <= 100000 THEN 0.15
        WHEN p.price > 100000 AND p.price <= 300000 THEN 0.20
        WHEN p.price > 300000 AND p.price <= 500000 THEN 0.25
        ELSE 0.30
      END AS persentase_gross_laba,

      p.price * (1 - t.discount_percentage) AS nett_sales

    FROM `projectkimiafarma-479816.kf_final_transaction.kf_final_transaction` AS t
    LEFT JOIN `projectkimiafarma-479816.kf_kantor_cabang.kf_kantor_cabang` AS c
      ON t.branch_id = c.branch_id
    LEFT JOIN `projectkimiafarma-479816.kf_product.kf_product` AS p
      ON t.product_id = p.product_id
)

SELECT
  main.*,
  (actual_price * persentase_gross_laba) - (actual_price - nett_sales) AS nett_profit,
  t.rating AS rating_transaksi

FROM main
LEFT JOIN `projectkimiafarma-479816.kf_final_transaction.kf_final_transaction` AS t
  ON main.transaction_id = t.transaction_id

ORDER BY date DESC;
