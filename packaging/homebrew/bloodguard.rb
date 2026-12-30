class Bloodguard < Formula
  desc "Blood implementation of Diffguard for detecting dangerous coding agent actions"
  homepage "https://github.com/sendilkumarn/bloodguard"
  version "0.1.0"
  license "Apache-2.0"

  on_macos do
    depends_on arch: :arm64

    url "https://github.com/sendilkumarn/bloodguard/releases/download/v#{version}/bloodguard-v#{version}-aarch64-apple-darwin.tar.gz"
    sha256 "REPLACE_WITH_MACOS_ARM64_SHA256"
  end

  on_linux do
    on_arm do
      url "https://github.com/sendilkumarn/bloodguard/releases/download/v#{version}/bloodguard-v#{version}-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "REPLACE_WITH_LINUX_ARM64_SHA256"
    end
    on_intel do
      url "https://github.com/sendilkumarn/bloodguard/releases/download/v#{version}/bloodguard-v#{version}-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "REPLACE_WITH_LINUX_X86_64_SHA256"
    end
  end

  def install
    bin.install "bloodguard"
  end

  test do
    assert_match "bloodguard #{version}", shell_output("#{bin}/bloodguard --version")
    assert_match "deletes project files recursively", shell_output("#{bin}/bloodguard explain 'rm -rf ./data'")
  end
end
