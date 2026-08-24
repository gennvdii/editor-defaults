# editor-defaults

Editor settings for indentation and whitespace, kept in one `.editorconfig`
with per-language overrides. A small installer renders the same defaults into
Vim or VS Code so both stay in sync.

## Quick start

git clone https://github.com/gennvdii/editor-defaults
cd editor-defaults
./install.sh --editor vim --root /tmp/editor-demo

## Flags

| Flag | Default | Meaning |
| --- | --- | --- |
| `--editor vim\|vscode` | auto-detected | Editor to render settings for |
| `--root PATH` | `$XDG_CONFIG_HOME` or `~/.config` | Destination root for generated files |
| `--dry-run` | off | Print rendered files instead of writing |
| `--check` | off | Compare the written file with the rendered defaults |
| `-h`, `--help` | | Print usage |

The standalone renderer accepts the same shape:

| Flag | Default | Meaning |
| --- | --- | --- |
| `--editor` | `vim` | Output format |
| `--size N` | `2` | Indent width |
| `--style space\|tab` | `space` | Indent character |

## Sample output

$ ./bin/editor-defaults --editor vscode --size 4
{
  "editor.tabSize": 4,
  "editor.insertSpaces": true,
  "files.trimTrailingWhitespace": true,
  "files.insertFinalNewline": true,
  "files.eol": "\n"
}

$ ./install.sh --editor vim --root /tmp/editor-demo
wrote /tmp/editor-demo/editor-defaults/indent.vim

## Exit codes

| Code | Meaning |
| --- | --- |
| `0` | Settings written or already up to date |
| `1` | `--check` found drift between disk and defaults |
| `2` | Unknown flag or unsupported editor |

## Tests

./tests/run_tests.sh

The harness checks `bash -n` on every script, renders both editors, validates
the generated JSON, and parses `config/defaults.toml` with the Python stdlib.
