class Duckpond < Formula
  desc "Encrypted environment-variable profiles with GPG or age passphrase"
  homepage "https://github.com/al-bashkir/duckpond"
  license "MIT"

  # No upstream x86_64-apple-darwin asset. The arch dep makes brew refuse
  # macOS Intel before any fetch. The on_intel stub reuses the arm64 URL only
  # so the formula passes the tap-syntax check on every runner. Replace the
  # stub with a real URL and drop the arch dep once upstream builds that target.
  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/al-bashkir/duckpond/releases/download/v0.2.1/duckpond-v0.2.1-aarch64-apple-darwin.tar.gz"
      sha256 "3f1b8e2c4a27ae83bb5b9ab34043453398c0cb28ddcc4f9fb4a545c39eaf12c2"
    end
    on_intel do
      url "https://github.com/al-bashkir/duckpond/releases/download/v0.2.1/duckpond-v0.2.1-aarch64-apple-darwin.tar.gz"
      sha256 "3f1b8e2c4a27ae83bb5b9ab34043453398c0cb28ddcc4f9fb4a545c39eaf12c2"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/al-bashkir/duckpond/releases/download/v0.2.1/duckpond-v0.2.1-aarch64-unknown-linux-musl.tar.gz"
      sha256 "7206704b6afb10c788c3445de85675080ac4d63c4c7e502e61210849fd0a6fea"
    end
    on_intel do
      url "https://github.com/al-bashkir/duckpond/releases/download/v0.2.1/duckpond-v0.2.1-x86_64-unknown-linux-musl.tar.gz"
      sha256 "0f00894bdba2eef19e7fd35fab9085ca449eb66d07bee3915afd0deac9dc015d"
    end
  end

  def install
    bin.install "duckpond"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/duckpond --version")
  end
end
