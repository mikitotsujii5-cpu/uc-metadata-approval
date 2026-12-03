"""変更されたSQLファイルをSQLウェアハウス上でサービスプリンシパルとして実行する。"""
import os
import re
import sys
import time
from pathlib import Path

from databricks.sdk import WorkspaceClient
from databricks.sdk.service.sql import StatementState

WAREHOUSE_ID = os.environ["DATABRICKS_WAREHOUSE_ID"]
RUN_URL = os.environ.get("GITHUB_RUN_URL", "manual")
GIT_SHA = os.environ.get("GITHUB_SHA", "unknown")


def split_statements(sql: str) -> list[str]:
    sql = re.sub(r"/\*.*?\*/", " ", sql, flags=re.S)
    sql = re.sub(r"--[^\n]*", " ", sql)
    return [s.strip() for s in sql.split(";") if s.strip()]


def execute(w: WorkspaceClient, stmt: str) -> None:
    # system.query.history の statement_text にGit情報を残して、PRと実行を突合できるようにする
    tagged = f"/* uc-metadata apply sha={GIT_SHA} run={RUN_URL} */\n{stmt}"
    resp = w.statement_execution.execute_statement(
        warehouse_id=WAREHOUSE_ID, statement=tagged, wait_timeout="50s",
    )
    while resp.status.state in (StatementState.PENDING, StatementState.RUNNING):
        time.sleep(2)
        resp = w.statement_execution.get_statement(resp.statement_id)
    if resp.status.state != StatementState.SUCCEEDED:
        err = resp.status.error.message if resp.status.error else resp.status.state
        raise RuntimeError(f"失敗: {err}\n{stmt}")


def main(paths: list[str]) -> int:
    if not paths:
        print("適用対象のファイルはありません")
        return 0
    w = WorkspaceClient()
    me = w.current_user.me()
    print(f"実行主体: {me.user_name} ({me.display_name})")
    failed = False
    for p in paths:
        print(f"==> {p}")
        for stmt in split_statements(Path(p).read_text(encoding="utf-8")):
            try:
                execute(w, stmt)
                print(f"    OK: {stmt.splitlines()[0][:100]}")
            except Exception as e:  # 1文の失敗で止めず、全体の結果を最後にまとめる
                failed = True
                print(f"    NG: {e}")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
