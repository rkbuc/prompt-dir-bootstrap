# shellcheck shell=bash
# Helpers for creating and reading prompt manifests.

manifest_write() {
  local path=$1
  local name=$2
  local created
  created=$(date -u +%Y-%m-%dT%H:%M:%SZ)
  cat > "$path" <<EOF
{
  "schema_version": 1,
  "name": "$name",
  "created_utc": "$created",
  "prompts": [
    {
      "id": "welcome",
      "file": "welcome.md",
      "tags": ["intro"]
    }
  ]
}
EOF
}

starter_write() {
  local path=$1
  local name=$2
  cat > "$path" <<EOF
# Welcome prompt: $name

You are a concise assistant. Answer with one short paragraph.
EOF
}

manifest_name() {
  local path=$1
  python3 - "$path" <<'PY'
import json
import sys
from pathlib import Path

data = json.loads(Path(sys.argv[1]).read_text(encoding='utf-8'))
print(data.get('name', ''))
PY
}
