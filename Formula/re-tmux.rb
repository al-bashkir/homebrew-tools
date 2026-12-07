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
      url "https://github.com/al-bashkir/re-tmux/releases/download/v0.2.1/retmux-v0.2.1-aarch64-macos.tar.gz"
      sha256 "13d6eb117ce417ce583c5ca85757f2075c0a7d19b813995d7806aff22d13f32d"
    end
    on_intel do
      url "https://github.com/al-bashkir/re-tmux/releases/download/v0.2.1/retmux-v0.2.1-aarch64-macos.tar.gz"
      sha256 "13d6eb117ce417ce583c5ca85757f2075c0a7d19b813995d7806aff22d13f32d"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/al-bashkir/re-tmux/releases/download/v0.2.1/retmux-v0.2.1-aarch64-linux.tar.gz"
      sha256 "0d91f32f021e167f83e75a113d56bd64907fc32f6c703dc7a5a819b0a82d530d"
    end
    on_intel do
      url "https://github.com/al-bashkir/re-tmux/releases/download/v0.2.1/retmux-v0.2.1-x86_64-linux.tar.gz"
      sha256 "8ed09007f2fc533501be8917d84158cb68004782ee5b13170b9664f9e930c18f"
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
