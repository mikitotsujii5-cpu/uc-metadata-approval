-- uc_metadata_demo.sales.customers
-- 本ファイルが uc_metadata_demo.sales.customers のメタデータの正。全量を宣言的に記述する。

COMMENT ON TABLE uc_metadata_demo.sales.customers IS
'顧客マスタ。CRMから日次連携。1行=1顧客。';

ALTER TABLE uc_metadata_demo.sales.customers ALTER COLUMN customer_id COMMENT '顧客ID';
ALTER TABLE uc_metadata_demo.sales.customers ALTER COLUMN customer_name COMMENT '顧客名';
ALTER TABLE uc_metadata_demo.sales.customers ALTER COLUMN email COMMENT '顧客メールアドレス';
ALTER TABLE uc_metadata_demo.sales.customers ALTER COLUMN prefecture COMMENT '所在都道府県';

ALTER TABLE uc_metadata_demo.sales.customers SET TAGS (
    'uc_demo_data_owner' = 'sales_dx',
    'uc_demo_data_domain' = 'sales'
);

ALTER TABLE uc_metadata_demo.sales.customers ALTER COLUMN email SET TAGS ('uc_demo_pii' = 'email');
ALTER TABLE uc_metadata_demo.sales.customers ALTER COLUMN customer_name SET TAGS ('uc_demo_pii' = 'name');
