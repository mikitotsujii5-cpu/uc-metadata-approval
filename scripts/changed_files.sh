#!/usr/bin/env bash
# 引数: BASE_SHA HEAD_SHA
# metadata/ と grants/ 配下で追加・変更された .sql を、実行順(スキーマ→テーブル→権限)に並べて出力する
# BASE_SHAが空/ゼロ(ブランチ初回push)の場合は全ファイルを対象にする
set -euo pipefail
BASE="${1:-}"; HEAD="$2"

if [[ -z "$BASE" || "$BASE" =~ ^0+$ ]]; then
  list=$(git ls-files -- 'metadata/*.sql' 'grants/*.sql')
else
  list=$(git diff --name-only --diff-filter=AM "$BASE" "$HEAD" -- 'metadata/*.sql' 'grants/*.sql')
fi

echo "$list" \
  | awk '
      /^metadata\/.*\/_schema\.sql$/ {print "1 " $0; next}
      /^metadata\//                   {print "2 " $0; next}
      /^grants\//                     {print "3 " $0; next}
    ' \
  | sort -k1,1n -k2,2 \
  | cut -d" " -f2
