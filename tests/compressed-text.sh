#!/usr/bin/env bash
# Tests that a compressed text file is highlighted exactly like its uncompressed counterpart.
# chroma has no AsciiDoc lexer, so README.adoc is printed with chroma's fallback lexer, and so should be README.adoc.gz.
# Both outputs are piped through bat, just like the Makefile does for the tests/outputs/*.expected files, so that a failing diff shows the escape sequences instead of interpreting them.
#
# tests/inputs/README.adoc.gz is expected to exist, the Makefile takes care of that.

set -euo pipefail

THIS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$THIS_DIR/.."

tmp_dir="$(mktemp --directory)"
trap 'rm -rf "$tmp_dir"' EXIT

# An empty config makes sure we test pistol's internal writers, and not an external command.
for input in README.adoc tests/inputs/README.adoc.gz; do
	"$ROOT_DIR/pistol" --config /dev/null "$ROOT_DIR/$input" 2>&1 |
		bat --decorations=never --show-all --color=always \
		> "$tmp_dir/$(basename "$input")"
done

if ! diff "$tmp_dir/README.adoc" "$tmp_dir/README.adoc.gz"; then
	tput setaf 1
	echo "README.adoc.gz is not highlighted like README.adoc"
	tput sgr0
	exit 1
fi
tput setaf 2
echo "README.adoc.gz is highlighted like README.adoc"
tput sgr0
