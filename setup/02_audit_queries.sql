-- SPが実行した文と、埋め込んだGit情報
SELECT start_time, executed_by, statement_text, execution_status
FROM system.query.history
WHERE executed_by = 'b05d1b8b-2460-4f5e-ab6d-984856d558ec'
  AND statement_text LIKE '/* uc-metadata apply%'
ORDER BY start_time DESC;

-- 承認フローを経ずにメタデータが変更されていないかの検知(SP以外によるUC変更操作)
SELECT event_time, user_identity.email, action_name, request_params
FROM system.access.audit
WHERE service_name = 'unityCatalog'
  AND action_name IN ('updateTable', 'updateSchema', 'updateTables', 'updateTagAssignments',
                      'updatePermissions', 'updateColumnTags')
  AND user_identity.email <> 'b05d1b8b-2460-4f5e-ab6d-984856d558ec'
  AND event_time > current_timestamp() - INTERVAL 1 DAY;

-- オーナーが管理グループ以外のテーブル
SELECT table_catalog, table_schema, table_name, table_owner
FROM system.information_schema.tables
WHERE table_catalog = 'uc_metadata_demo' AND table_schema <> 'information_schema'
  AND table_owner <> 'uc_metadata_admins';
