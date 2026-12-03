# typed: false
# frozen_string_literal: true

# Written by scripts/update-formula.sh. Change the script, not this file.
class Nucleate < Formula
  desc "Multi-repo session workspaces for coding agents"
  homepage "https://nucarium.dev"
  version "0.18.0"
  license any_of: ["MIT", "Apache-2.0"]

  uses_from_macos "git"

  on_macos do
    on_arm do
      url "https://github.com/nucarium/nucarium-cli/releases/download/v0.18.0/nucleate-v0.18.0-aarch64-apple-darwin.tar.gz"
      sha256 "14d438bd2d29ed858ceca1957dc7302897777276c2965f58079293807f422c60"
    end
    on_intel do
      url "https://github.com/nucarium/nucarium-cli/releases/download/v0.18.0/nucleate-v0.18.0-x86_64-apple-darwin.tar.gz"
      sha256 "eec2d78e87836df4bbdcd9a14d86d7ac66e31ac0fdd087cfa09d71607b22c82f"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/nucarium/nucarium-cli/releases/download/v0.18.0/nucleate-v0.18.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "07f12eabd2aba27690ee12001c03f468b8ec6579a2921ba171d3f7405246ba07"
    end
    on_intel do
      url "https://github.com/nucarium/nucarium-cli/releases/download/v0.18.0/nucleate-v0.18.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "2a043e2efe147808bd68d3bcdac257f06d6fbca86c87cb8155b013931cad9286"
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
