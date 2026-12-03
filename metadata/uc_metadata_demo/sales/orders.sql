-- uc_metadata_demo.sales.orders
-- 本ファイルが uc_metadata_demo.sales.orders のメタデータの正。全量を宣言的に記述する。

COMMENT ON TABLE uc_metadata_demo.sales.orders IS
'受注明細。基幹システム(SAP)から日次連携。1行=1受注明細行。';

ALTER TABLE uc_metadata_demo.sales.orders ALTER COLUMN order_id COMMENT '受注ID。SAPの受注番号と一致';
ALTER TABLE uc_metadata_demo.sales.orders ALTER COLUMN customer_id COMMENT '顧客ID。uc_metadata_demo.sales.customers.customer_idを参照';
ALTER TABLE uc_metadata_demo.sales.orders ALTER COLUMN order_date COMMENT '受注日(JST)';
ALTER TABLE uc_metadata_demo.sales.orders ALTER COLUMN amount_jpy COMMENT '受注金額(税抜、円)。返金分はマイナス計上';
ALTER TABLE uc_metadata_demo.sales.orders ALTER COLUMN customer_email COMMENT '顧客メールアドレス。マスキング必須。';

ALTER TABLE uc_metadata_demo.sales.orders SET TAGS (
    'uc_demo_data_owner' = 'sales_dx',
    'uc_demo_data_domain' = 'sales',
    'uc_demo_retention_days' = '1825'
);

ALTER TABLE uc_metadata_demo.sales.orders ALTER COLUMN customer_email SET TAGS ('uc_demo_pii' = 'email');

ALTER TABLE uc_metadata_demo.sales.orders SET TBLPROPERTIES (
    'delta.enableChangeDataFeed' = 'true'
);

-- 削除が必要な場合は一時的にUNSETを書き、適用後のPRで消す
-- ALTER TABLE uc_metadata_demo.sales.orders UNSET TAGS ('legacy_flag');
