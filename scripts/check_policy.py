"""メタデータ管理リポジトリで許可しないSQL文を検出する。"""
import re
import sys
from pathlib import Path

FORBIDDEN = [
    r"\bDROP\s+(TABLE|SCHEMA|CATALOG|VIEW)\b",
    r"\bCREATE\s+(OR\s+REPLACE\s+)?(TABLE|SCHEMA|CATALOG|VIEW)\b",
    r"\bALTER\s+TABLE\b.*\b(ADD|DROP|RENAME)\s+COLUMNS?\b",
    r"\bALTER\s+(TABLE|SCHEMA|CATALOG)\b.*\bOWNER\s+TO\b",  # オーナー変更はこのフロー外(管理者作業)
    r"^\s*(DELETE|UPDATE|INSERT|MERGE|TRUNCATE)\b",
    r"\bGRANT\b.*\bMANAGE\b",                  # MANAGEの付与は禁止
    r"\bGRANT\b.*\bALL\s+PRIVILEGES\b",
]


def strip_comments(sql: str) -> str:
    sql = re.sub(r"/\*.*?\*/", " ", sql, flags=re.S)
    return re.sub(r"--[^\n]*", " ", sql)


def main(paths: list[str]) -> int:
    violations = []
    for p in paths:
        text = strip_comments(Path(p).read_text(encoding="utf-8"))
        for stmt in [s.strip() for s in text.split(";") if s.strip()]:
            for pat in FORBIDDEN:
                if re.search(pat, stmt, flags=re.I | re.S):
                    violations.append(f"{p}: 禁止パターン [{pat}]\n    {stmt[:120]}")
    if violations:
        print("ポリシー違反が見つかりました:")
        print("\n".join(violations))
        return 1
    print("ポリシーチェックOK")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
