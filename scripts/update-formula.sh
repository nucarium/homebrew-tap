#!/bin/sh
# Writes Formula/nucleate.rb for one release of nucleate.
#
#   scripts/update-formula.sh 0.1.1
#
# It downloads the release's four archives from github.com/nucarium/nucarium-cli
# and writes each one's SHA-256 into the formula. Nothing else is edited by
# hand: to change the formula, change this script.
#
# It refuses a version that is not newer than the formula's, unless it is the
# same version with the same archives, which changes nothing. When the
# checksums are also given in the environment (SHA256_<TARGET>, with the target
# in capitals and underscores, which is how the release tells this repository
# about itself), an archive that does not hash to its checksum is refused.
#
# The archives are kept in ARCHIVES when it is set, and removed otherwise.
set -eu

repo=nucarium/nucarium-cli
version=${1:-}
case $version in
  '' | *[!0-9.]* | .* | *. | *..*)
    echo "usage: scripts/update-formula.sh <version>, for example 0.1.1" >&2
    exit 2
    ;;
esac
tag=v$version
root=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
out=$root/Formula/nucleate.rb

archive() { printf 'nucleate-%s-%s.tar.gz' "$tag" "$1"; }
url() { printf 'https://github.com/%s/releases/download/%s/%s' "$repo" "$tag" "$(archive "$1")"; }

sha256() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | cut -d' ' -f1
  else
    shasum -a 256 "$1" | cut -d' ' -f1
  fi
}

# Whether version $1 is newer than version $2, both like 1.2.3.
newer() {
  [ "$1" != "$2" ] && [ "$(printf '%s\n%s\n' "$1" "$2" | sort -t. -k1,1n -k2,2n -k3,3n | tail -n 1)" = "$1" ]
}

if [ -n "${ARCHIVES:-}" ]; then
  dir=$ARCHIVES
  mkdir -p "$dir"
else
  dir=$(mktemp -d)
  trap 'rm -rf "$dir"' EXIT
fi

# Downloads one target's archive and prints its SHA-256.
checksum() {
  file=$dir/$(archive "$1")
  curl -fsSL --proto '=https' --retry 3 -o "$file" "$(url "$1")" ||
    { echo "could not download $(url "$1")" >&2; exit 1; }
  sum=$(sha256 "$file")
  name=SHA256_$(printf '%s' "$1" | tr 'a-z-' 'A-Z_')
  given=$(eval "printf '%s' \"\${$name:-}\"")
  if [ -n "$given" ] && [ "$given" != "$sum" ]; then
    echo "$(archive "$1") hashes to $sum, not the $given it was sent with" >&2
    exit 1
  fi
  printf '%s' "$sum"
}

current=
if [ -f "$out" ]; then
  current=$(sed -n 's/^  version "\(.*\)"$/\1/p' "$out")
fi
if [ -n "$current" ] && [ "$current" != "$version" ] && ! newer "$version" "$current"; then
  echo "the formula is at nucleate $current, which is newer than $version" >&2
  exit 1
fi

mac_arm=$(checksum aarch64-apple-darwin)
mac_intel=$(checksum x86_64-apple-darwin)
linux_arm=$(checksum aarch64-unknown-linux-musl)
linux_intel=$(checksum x86_64-unknown-linux-musl)

formula() {
  cat <<FORMULA
# typed: false
# frozen_string_literal: true

# Written by scripts/update-formula.sh. Change the script, not this file.
class Nucleate < Formula
  desc "Multi-repo session workspaces for coding agents"
  homepage "https://nucarium.dev"
  version "$version"
  license any_of: ["MIT", "Apache-2.0"]

  uses_from_macos "git"

  on_macos do
    on_arm do
      url "$(url aarch64-apple-darwin)"
      sha256 "$mac_arm"
    end
    on_intel do
      url "$(url x86_64-apple-darwin)"
      sha256 "$mac_intel"
    end
  end

  on_linux do
    on_arm do
      url "$(url aarch64-unknown-linux-musl)"
      sha256 "$linux_arm"
    end
    on_intel do
      url "$(url x86_64-unknown-linux-musl)"
      sha256 "$linux_intel"
    end
  end

  def install
    bin.install "nucleate", "nucleated"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/nucleate --version")
    assert_match version.to_s, shell_output("#{bin}/nucleated --version")
  end
end
FORMULA
}

# The same version again changes nothing, and must not change the archives:
# a release asset is never replaced.
if [ "$current" = "$version" ]; then
  if formula | cmp -s - "$out"; then
    echo "Formula/nucleate.rb is already at nucleate $version"
    exit 0
  fi
  echo "the formula is at nucleate $version with other checksums; look at that release before changing it" >&2
  exit 1
fi

mkdir -p "$root/Formula"
formula >"$out"
echo "wrote Formula/nucleate.rb for nucleate $version"
