class Sshelf < Formula
  desc "TUI for managing SSH connections"
  homepage "https://github.com/al-bashkir/sshelf"
  license "MIT"
  # Renamed from ssh-tui (last 1.3.4); version restarted at 0.1.0, so bump the scheme to upgrade migrated installs.
  version_scheme 1

  on_macos do
    on_arm do
      url "https://github.com/al-bashkir/sshelf/releases/download/v0.5.0/sshelf_v0.5.0_darwin_arm64.tar.gz"
      sha256 "4cec9eeaa18f6847ae916ff924c6c46ad1128d69b5334f5924b6be58de6f2a37"
    end
    on_intel do
      url "https://github.com/al-bashkir/sshelf/releases/download/v0.5.0/sshelf_v0.5.0_darwin_amd64.tar.gz"
      sha256 "8544827b044033a289cb0644ce1914675b7f41d6ce19ae7acfd269a40edfedae"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/al-bashkir/sshelf/releases/download/v0.5.0/sshelf_v0.5.0_linux_arm64.tar.gz"
      sha256 "4f1a38059b62fa2a565702e910e757e5ae86c5cf14992862d417f27782aa2b36"
    end
    on_intel do
      url "https://github.com/al-bashkir/sshelf/releases/download/v0.5.0/sshelf_v0.5.0_linux_amd64.tar.gz"
      sha256 "271ae07f12253a98b29ee4070068713799f842481aa972cf942af03b05f95963"
    end
  end

  def install
    bin.install "sshelf"
    generate_completions_from_executable(bin/"sshelf", "completion", shells: [:bash, :zsh])
  end

  test do
    assert_path_exists bin/"sshelf"
    assert_predicate bin/"sshelf", :executable?
  end
end
