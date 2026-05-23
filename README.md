# prompt-dir-bootstrap

This is a small bootstrap helper for prompt folders. It creates `prompts/manifest.json` and a starter `welcome.md`, then checks that every manifest entry points to a non-empty Markdown file. The scripts stay close to plain Bash and Python's standard library so they are easy to read and change.

## What it does
- `bin/prompts-init` accepts `--root`, `--name`, and `--force`.
- It creates the prompts directory if needed.
- Existing files are left alone unless `--force` is passed.
- Manifest entries must have unique ids and `.md` files.
- The lint step fails when a listed prompt is missing or empty.

## Usage
```sh
bin/prompts-init --root ./workspace --name demo
bin/prompts-init --root ./workspace --name demo --force
```

The first run writes:
```text
workspace/prompts/manifest.json
workspace/prompts/welcome.md
```

## Layout
- `bin/prompts-init`: command line entry point.
- `lib/manifest.sh`: writes the manifest and starter prompt.
- `lib/lint.sh`: JSON and file checks.
- `prompts/`: checked-in example manifest and prompt.
- `tests/run-tests.sh`: shell tests for the main flows.

## Edge cases
- Names may use letters, digits, dot, underscore, and hyphen.
- Re-running without `--force` should not change files.
- A missing prompt file is treated as a lint error.

## Tests
```sh
tests/run-tests.sh
```

## Limits
This is a starter scaffold, not a full prompt registry. It does not fetch dependencies or manage versions.
