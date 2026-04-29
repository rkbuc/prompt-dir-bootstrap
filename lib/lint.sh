# shellcheck shell=bash
# Validation helpers for prompt manifests and prompt files.

lint_manifest() {
  local path=$1
  if [ ! -f "$path" ]; then
    printf 'missing manifest: %s\n' "$path" >&2
    return 1
  fi
  python3 - "$path" <<'PY'
import json
import sys
from pathlib import Path

path = Path(sys.argv[1])
try:
    data = json.loads(path.read_text(encoding='utf-8'))
except json.JSONDecodeError as exc:
    print('invalid json:', exc, file=sys.stderr)
    raise SystemExit(1)

if data.get('schema_version') != 1:
    print('schema_version must be 1', file=sys.stderr)
    raise SystemExit(1)
prompts = data.get('prompts')
if not isinstance(prompts, list) or not prompts:
    print('prompts must be a non-empty list', file=sys.stderr)
    raise SystemExit(1)
seen = set()
for item in prompts:
    if not isinstance(item, dict):
        print('prompt entry must be an object', file=sys.stderr)
        raise SystemExit(1)
    prompt_id = item.get('id')
    file_name = item.get('file')
    if not isinstance(prompt_id, str) or not prompt_id:
        print('prompt id must be a non-empty string', file=sys.stderr)
        raise SystemExit(1)
    if prompt_id in seen:
        print('duplicate prompt id:', prompt_id, file=sys.stderr)
        raise SystemExit(1)
    seen.add(prompt_id)
    if not isinstance(file_name, str) or not file_name.endswith('.md'):
        print('prompt file must end with .md:', file_name, file=sys.stderr)
        raise SystemExit(1)
PY
}

lint_prompts() {
  local dir=$1
  local manifest="$dir/manifest.json"
  local missing=0
  if [ ! -d "$dir" ]; then
    printf 'missing prompts dir: %s\n' "$dir" >&2
    return 1
  fi
  while IFS= read -r rel; do
    if [ ! -f "$dir/$rel" ]; then
      printf 'missing prompt: %s\n' "$rel" >&2
      missing=1
    fi
  done < <(python3 - "$manifest" <<'PY'
import json
import sys
from pathlib import Path

data = json.loads(Path(sys.argv[1]).read_text(encoding='utf-8'))
for item in data.get('prompts', []):
    print(item['file'])
PY
)
  return "$missing"
}
