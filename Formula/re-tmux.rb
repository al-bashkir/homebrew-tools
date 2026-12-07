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
      url "https://github.com/al-bashkir/re-tmux/releases/download/v0.2.2/retmux-v0.2.2-aarch64-macos.tar.gz"
      sha256 "19e100a08329267f516987906bda192368eedb559c58b27ffcdcd70719508bc6"
    end
    on_intel do
      url "https://github.com/al-bashkir/re-tmux/releases/download/v0.2.2/retmux-v0.2.2-aarch64-macos.tar.gz"
      sha256 "19e100a08329267f516987906bda192368eedb559c58b27ffcdcd70719508bc6"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/al-bashkir/re-tmux/releases/download/v0.2.2/retmux-v0.2.2-aarch64-linux.tar.gz"
      sha256 "ebeb9f2e265188f3301e11b5be2d9aac6137df2b8f0b07017a03cd05a8bca61d"
    end
    on_intel do
      url "https://github.com/al-bashkir/re-tmux/releases/download/v0.2.2/retmux-v0.2.2-x86_64-linux.tar.gz"
      sha256 "b5db48f6c58a7416620f0d9a2baffb83dc08e2cd0f7b53e482fc8815ca95509a"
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
