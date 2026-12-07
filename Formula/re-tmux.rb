class ReTmux < Formula
  desc "Rust port of tmux with a built-in status bar and an AI agent sidebar"
  homepage "https://github.com/al-bashkir/re-tmux"
  license "ISC"

  # No upstream x86_64-apple-darwin asset. The arch dep makes brew refuse
  # macOS Intel before any fetch. The on_intel stub reuses the arm64 URL only
  # so the formula passes the tap-syntax check on every runner. Replace the
  # stub with a real URL and drop the arch dep once upstream builds that target.
  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/al-bashkir/re-tmux/releases/download/v0.2.3/retmux-v0.2.3-aarch64-macos.tar.gz"
      sha256 "bdc08da6225c9a28f0567990e2543a8770ecbbe719c9d0a736d5bac75aae7ae0"
    end
    on_intel do
      url "https://github.com/al-bashkir/re-tmux/releases/download/v0.2.3/retmux-v0.2.3-aarch64-macos.tar.gz"
      sha256 "bdc08da6225c9a28f0567990e2543a8770ecbbe719c9d0a736d5bac75aae7ae0"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/al-bashkir/re-tmux/releases/download/v0.2.3/retmux-v0.2.3-aarch64-linux.tar.gz"
      sha256 "5af577b7f281124c4ed80f1a249f8c853796b027af28f1a8fc074c18bd4e0a83"
    end
    on_intel do
      url "https://github.com/al-bashkir/re-tmux/releases/download/v0.2.3/retmux-v0.2.3-x86_64-linux.tar.gz"
      sha256 "085f0e78fd6f30d3a5dc0af584d3449b70a937ca3f9b1a5c4d3ca105ff9b833a"
    end
  end

  def install
    bin.install "retmux"
  end

  test do
    # `retmux -V` prints the tmux version it matches (e.g. "tmux 3.8"), not its own.
    assert_match "tmux", shell_output("#{bin}/retmux -V")
  end
end
