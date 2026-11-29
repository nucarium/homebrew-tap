# typed: false
# frozen_string_literal: true

# Written by scripts/update-formula.sh. Change the script, not this file.
class Nucleate < Formula
  desc "Multi-repo session workspaces for coding agents"
  homepage "https://nucarium.dev"
  version "0.17.3"
  license any_of: ["MIT", "Apache-2.0"]

  uses_from_macos "git"

  on_macos do
    on_arm do
      url "https://github.com/nucarium/nucarium-cli/releases/download/v0.17.3/nucleate-v0.17.3-aarch64-apple-darwin.tar.gz"
      sha256 "81573fad5f5bc83628d185137218fd3cf79d98258dfadf6bcc3f4cdd2013c3ae"
    end
    on_intel do
      url "https://github.com/nucarium/nucarium-cli/releases/download/v0.17.3/nucleate-v0.17.3-x86_64-apple-darwin.tar.gz"
      sha256 "9b4995a90abd9b1bc7aa44d32607fd8cf11556ddacf579870446caadee4b85bf"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/nucarium/nucarium-cli/releases/download/v0.17.3/nucleate-v0.17.3-aarch64-unknown-linux-musl.tar.gz"
      sha256 "4aded230adc7d53d1060c4fae0f5a45150f23a621301af8b4041b204671aa009"
    end
    on_intel do
      url "https://github.com/nucarium/nucarium-cli/releases/download/v0.17.3/nucleate-v0.17.3-x86_64-unknown-linux-musl.tar.gz"
      sha256 "7b6ee3fc319d07c00d0eb0ee09e4632087a028c8c933f2a5d6e9c78c421bc893"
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
