class Bloodguard < Formula
  desc "Catch common dangerous actions by coding agents before they run"
  homepage "https://github.com/sendilkumarn/bloodguard"
  version "0.1.0"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/sendilkumarn/bloodguard/releases/download/v#{version}/bloodguard-v#{version}-aarch64-apple-darwin.tar.gz"
      sha256 "REPLACE_WITH_MACOS_ARM64_SHA256"
    else
      url "https://github.com/sendilkumarn/bloodguard/releases/download/v#{version}/bloodguard-v#{version}-x86_64-apple-darwin.tar.gz"
      sha256 "REPLACE_WITH_MACOS_X86_64_SHA256"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/sendilkumarn/bloodguard/releases/download/v#{version}/bloodguard-v#{version}-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "REPLACE_WITH_LINUX_ARM64_SHA256"
    else
      url "https://github.com/sendilkumarn/bloodguard/releases/download/v#{version}/bloodguard-v#{version}-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "REPLACE_WITH_LINUX_X86_64_SHA256"
    end
  end

  def install
    bin.install "bloodguard"
  end

  test do
    assert_match "bloodguard #{version}", shell_output("#{bin}/bloodguard --version")
    output = shell_output("#{bin}/bloodguard explain 'rm -rf /tmp/example'")
    assert_match(/delete|rm/i, output)
  end
end
