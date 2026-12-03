# typed: false
# frozen_string_literal: true

# Written by scripts/update-formula.sh. Change the script, not this file.
class Nucleate < Formula
  desc "Multi-repo session workspaces for coding agents"
  homepage "https://nucarium.dev"
  version "0.19.0"
  license any_of: ["MIT", "Apache-2.0"]

  uses_from_macos "git"

  on_macos do
    on_arm do
      url "https://github.com/nucarium/nucarium-cli/releases/download/v0.19.0/nucleate-v0.19.0-aarch64-apple-darwin.tar.gz"
      sha256 "a5a01ba34ef14c808d6d3636321728b329b24b6b373e863741eb7f639b0805c3"
    end
    on_intel do
      url "https://github.com/nucarium/nucarium-cli/releases/download/v0.19.0/nucleate-v0.19.0-x86_64-apple-darwin.tar.gz"
      sha256 "e1fb64dd1f18253aeeadc28d492060ba40686cfc4ba5198533fa177f62d57555"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/nucarium/nucarium-cli/releases/download/v0.19.0/nucleate-v0.19.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "7e60f4ef14b952e685205a727520995a4d790d66569970ecb06de45825b68a2f"
    end
    on_intel do
      url "https://github.com/nucarium/nucarium-cli/releases/download/v0.19.0/nucleate-v0.19.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "f2b64ae980a587eb035c60681bfd9197dde4d7b66dce31477e8ce895ca88e52c"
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
