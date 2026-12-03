# typed: false
# frozen_string_literal: true

# Written by scripts/update-formula.sh. Change the script, not this file.
class Nucleate < Formula
  desc "Multi-repo session workspaces for coding agents"
  homepage "https://nucarium.dev"
  version "0.19.1"
  license any_of: ["MIT", "Apache-2.0"]

  uses_from_macos "git"

  on_macos do
    on_arm do
      url "https://github.com/nucarium/nucarium-cli/releases/download/v0.19.1/nucleate-v0.19.1-aarch64-apple-darwin.tar.gz"
      sha256 "d8d1a74ffbb285e03260ae505d9128a258f5e2e5c881f0942bb23b9ddd6dd1d0"
    end
    on_intel do
      url "https://github.com/nucarium/nucarium-cli/releases/download/v0.19.1/nucleate-v0.19.1-x86_64-apple-darwin.tar.gz"
      sha256 "8d2c9d6d806e4bcb14effdd1fa931ac6fd36a18575ee3b584d030199d5bffa9a"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/nucarium/nucarium-cli/releases/download/v0.19.1/nucleate-v0.19.1-aarch64-unknown-linux-musl.tar.gz"
      sha256 "8504d9808341943c706ebdb563ec77401595ad151c213a606fdacda9bf436e63"
    end
    on_intel do
      url "https://github.com/nucarium/nucarium-cli/releases/download/v0.19.1/nucleate-v0.19.1-x86_64-unknown-linux-musl.tar.gz"
      sha256 "7a341f08fd503a388d25b92c310d4b5ecd9143816799385d65435c945dfe5aed"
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
