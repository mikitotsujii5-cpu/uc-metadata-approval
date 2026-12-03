-- 管理者が一度だけ実行する初期セットアップ(このファイルはapply対象外)
CREATE CATALOG IF NOT EXISTS uc_metadata_demo COMMENT 'UCメタデータ承認フローのデモ用カタログ';
CREATE SCHEMA IF NOT EXISTS uc_metadata_demo.sales;

CREATE TABLE IF NOT EXISTS uc_metadata_demo.sales.customers (
  customer_id BIGINT, customer_name STRING, email STRING, prefecture STRING
);
CREATE TABLE IF NOT EXISTS uc_metadata_demo.sales.orders (
  order_id BIGINT, customer_id BIGINT, order_date DATE, amount_jpy DECIMAL(18,0), customer_email STRING
);

INSERT INTO uc_metadata_demo.sales.customers VALUES
  (1, '山田太郎', 'taro@example.com', '東京都'),
  (2, '佐藤花子', 'hanako@example.com', '大阪府'),
  (3, '鈴木一郎', 'ichiro@example.com', '愛知県');
INSERT INTO uc_metadata_demo.sales.orders VALUES
  (1001, 1, DATE'2026-11-01', 12000, 'taro@example.com'),
  (1002, 2, DATE'2026-11-02', 54000, 'hanako@example.com'),
  (1003, 1, DATE'2026-11-05', 8000,  'taro@example.com');

-- 変更権限の封じ込め: オーナーを管理グループ(メンバーはSPのみ)へ移す
GRANT USE CATALOG ON CATALOG uc_metadata_demo TO `uc_metadata_admins`;
ALTER SCHEMA uc_metadata_demo.sales OWNER TO `uc_metadata_admins`;
ALTER TABLE uc_metadata_demo.sales.orders OWNER TO `uc_metadata_admins`;
ALTER TABLE uc_metadata_demo.sales.customers OWNER TO `uc_metadata_admins`;

-- 利用者には参照系のみ
GRANT USE CATALOG ON CATALOG uc_metadata_demo TO `sales_analysts`;
