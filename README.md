# editor-defaults

Editor settings for indentation and whitespace, with per-language overrides. The entry point is `.editorconfig`; `config/defaults.json` mirrors the same profile for scripts and checks.

## Quick start

```sh
./bin/editor-defaults list
./bin/editor-defaults show '*.py'
./bin/editor-defaults check src/main.py
```

`check` exits non-zero on trailing whitespace or a missing final newline.

## Commands

| command | args | what it does |
| --- | --- | --- |
| `list` | none | print section names from `.editorconfig` |
| `show` | section | print settings for a section |
| `check` | one or more files | check trailing whitespace and final newline |
| `json` | none | print the JSON defaults path |

`show` accepts exact section names such as `*.go`, `Makefile`, `*.md`, or `ssh_config`. The `*` section is included in every lookup.

## Exit codes

| code | meaning |
| --- | --- |
| 0 | command succeeded, files are clean |
| 1 | `check` found whitespace or newline problems |
| 2 | bad command or missing argument |

## Sample input

```ini
[*.py]
indent_size = 4
max_line_length = 88

[ssh_config]
indent_size = 4
```

```sh
./bin/editor-defaults show '*.py'
```

```text
[*.py]
indent_size = 4
max_line_length = 88
```

## Tests

```sh
./tests/run-tests.sh
```

The test runner validates `config/defaults.json` with Python's standard library, checks section lookup, and covers the whitespace guard.
