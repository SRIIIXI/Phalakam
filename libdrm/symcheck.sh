#!/bin/sh
# symcheck.sh <shared-lib> <symbols-file> <nm>
# POSIX sh + awk replacement for upstream symbols-check.py (stricter side only):
# FAILS if a symbol listed in the file is not exported by the library.
# Extra exported symbols are printed as warnings, not failures.
lib=$1; list=$2; nm=$3
[ -r "$lib" ] && [ -r "$list" ] && [ -n "$nm" ] || { echo "usage: $0 lib list nm" >&2; exit 2; }
tmp=$(mktemp -d) || exit 2
trap 'rm -rf "$tmp"' EXIT
"$nm" -D --defined-only "$lib" | awk 'NF>=3 {print $3}' | sed 's/@.*//' | sort -u > "$tmp/have"
sed -e 's/#.*//' -e 's/[[:space:]]*$//' "$list" | grep -v '^$' | sort -u > "$tmp/want"
[ -s "$tmp/have" ] || { echo "no exported symbols read from $lib" >&2; exit 2; }
comm -13 "$tmp/have" "$tmp/want" > "$tmp/missing"
comm -23 "$tmp/have" "$tmp/want" > "$tmp/extra"
[ -s "$tmp/extra" ] && { echo "warning: exported but not in list:"; sed 's/^/  /' "$tmp/extra"; }
if [ -s "$tmp/missing" ]; then echo "FAIL: listed but not exported:"; sed 's/^/  /' "$tmp/missing"; exit 1; fi
echo "OK: all $(wc -l < "$tmp/want" | tr -d ' ') listed symbols exported"
