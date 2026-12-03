# uc-metadata-approval

Unity Catalogのメタデータ(コメント/タグ/TBLPROPERTIES/権限)をPR承認経由でのみ変更するためのリポジトリ。

## フロー

1. ブランチを切り `metadata/` または `grants/` 配下のSQLを編集してPRを作成
2. `pr-validate` がSQL Lint・禁止文チェックを実行し、適用予定SQLをPRにコメント
3. mainへマージすると `apply` が起動し、Environment `production` のレビュワー承認待ちになる
4. 承認すると、サービスプリンシパル `sp-uc-metadata-deployer` がGitHub OIDCで認証し、SQLウェアハウス上で適用

## 環境

| 項目 | 値 |
|---|---|
| Workspace | https://dbc-8f8d45c8-552d.cloud.databricks.com |
| 対象 | `uc_metadata_demo.sales` (orders, customers) |
| SP | `sp-uc-metadata-deployer` (application_id `b05d1b8b-2460-4f5e-ab6d-984856d558ec`) |
| 管理グループ | `uc_metadata_admins` (メンバーはSPのみ。スキーマ/テーブルのオーナー) |
| SQLウェアハウス | `uc-metadata-apply` (`0f792c6982370d65`) |
| 認証 | Workload Identity Federation (`repo:mikitotsujii5-cpu@240644868/uc-metadata-approval@1481781399:environment:production`) |

`setup/` は管理者が一度だけ手動実行する初期化SQLと監査クエリで、applyの対象外。
