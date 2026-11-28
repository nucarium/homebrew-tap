#!/bin/sh
# Tests for update-formula.sh, in a scratch copy of this repository with a
# stand-in for curl that serves archives from a folder.
#
#   sh scripts/update-formula.test.sh
set -eu

here=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
failures=0

mkdir -p "$work/repo/scripts" "$work/repo/Formula" "$work/bin" "$work/served"
cp "$here/update-formula.sh" "$work/repo/scripts/"
script=$work/repo/scripts/update-formula.sh
formula=$work/repo/Formula/nucleate.rb

# The stand-in serves https://.../<name> from served/<name>, as curl -o does.
cat >"$work/bin/curl" <<'STUB'
#!/bin/sh
out= url=
while [ $# -gt 0 ]; do
  case $1 in
    -o) out=$2; shift ;;
    https://*) url=$1 ;;
  esac
  shift
done
[ -f "$SERVED/${url##*/}" ] || exit 22
cp "$SERVED/${url##*/}" "$out"
STUB
chmod +x "$work/bin/curl"
export SERVED="$work/served" PATH="$work/bin:$PATH"

targets="aarch64-apple-darwin x86_64-apple-darwin aarch64-unknown-linux-musl x86_64-unknown-linux-musl"
# serve <version> <content>: one archive per target, each with its own bytes.
serve() {
  for target in $targets; do
    printf '%s %s %s' "$1" "$target" "$2" >"$work/served/nucleate-v$1-$target.tar.gz"
  done
}
hash_of() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d' ' -f1
}

check() {
  if [ "$2" = true ]; then
    echo "ok   $1"
  else
    echo "FAIL $1"
    failures=$((failures + 1))
  fi
}
runs() { if sh "$script" "$@" >"$work/out" 2>&1; then echo true; else echo false; fi; }
refused() { if sh "$script" "$@" >"$work/out" 2>&1; then echo false; else echo true; fi; }
same() { if cmp -s "$1" "$2"; then echo true; else echo false; fi; }
has() { if grep -qx "$1" "$formula"; then echo true; else echo false; fi; }

serve 0.9.0 first
check "writes the formula for a release" "$(runs 0.9.0)"
sums_ok=true
for target in $targets; do
  grep -q "sha256 \"$(hash_of "$work/served/nucleate-v0.9.0-$target.tar.gz")\"" "$formula" || sums_ok=false
done
check "each checksum is the hash of the archive downloaded" "$sums_ok"
check "the version is written" "$(has '  version "0.9.0"')"
cp "$formula" "$work/at-0.9.0"

check "the same release again changes nothing" "$(runs 0.9.0)"
check "  and leaves the formula as it was" "$(same "$formula" "$work/at-0.9.0")"

serve 0.9.0 replaced
check "the same version with other archives is refused" "$(refused 0.9.0)"
check "  and leaves the formula as it was" "$(same "$formula" "$work/at-0.9.0")"

serve 0.8.0 older
check "an older version is refused" "$(refused 0.8.0)"
check "  and leaves the formula as it was" "$(same "$formula" "$work/at-0.9.0")"

serve 0.10.0 newer
check "a sent checksum that does not match is refused" \
  "$(SHA256_X86_64_UNKNOWN_LINUX_MUSL=0000000000000000000000000000000000000000000000000000000000000000 refused 0.10.0)"
check "  and leaves the formula as it was" "$(same "$formula" "$work/at-0.9.0")"

rm "$work/served/nucleate-v0.10.0-aarch64-apple-darwin.tar.gz"
check "a missing archive is refused" "$(refused 0.10.0)"
check "  and leaves the formula as it was" "$(same "$formula" "$work/at-0.9.0")"

serve 0.10.0 newer
check "0.10.0 is newer than 0.9.0, with the checksums it was sent" \
  "$(SHA256_X86_64_UNKNOWN_LINUX_MUSL=$(hash_of "$work/served/nucleate-v0.10.0-x86_64-unknown-linux-musl.tar.gz") runs 0.10.0)"
check "  and is written" "$(has '  version "0.10.0"')"

serve 0.11.0 kept
ARCHIVES="$work/kept" sh "$script" 0.11.0 >/dev/null
kept=true
for target in $targets; do [ -f "$work/kept/nucleate-v0.11.0-$target.tar.gz" ] || kept=false; done
check "ARCHIVES keeps the downloaded archives" "$kept"

[ "$failures" -eq 0 ] || { echo "$failures failed"; exit 1; }
