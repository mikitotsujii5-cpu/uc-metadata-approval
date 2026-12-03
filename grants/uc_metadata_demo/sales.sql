GRANT USE SCHEMA, SELECT ON SCHEMA uc_metadata_demo.sales TO `sales_analysts`;
-- 権限剥奪は明示的にREVOKEを書く
-- REVOKE SELECT ON SCHEMA uc_metadata_demo.sales FROM `old_team`;
