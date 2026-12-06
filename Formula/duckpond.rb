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
      url "https://github.com/al-bashkir/duckpond/releases/download/v0.2.2/duckpond-v0.2.2-aarch64-apple-darwin.tar.gz"
      sha256 "42e1964bbf2994cead06356fde67622968c1589cc3494c667695ab60315135b3"
    end
    on_intel do
      url "https://github.com/al-bashkir/duckpond/releases/download/v0.2.2/duckpond-v0.2.2-aarch64-apple-darwin.tar.gz"
      sha256 "42e1964bbf2994cead06356fde67622968c1589cc3494c667695ab60315135b3"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/al-bashkir/duckpond/releases/download/v0.2.2/duckpond-v0.2.2-aarch64-unknown-linux-musl.tar.gz"
      sha256 "b2c5df075569e5dffc5c6188db879d16bd09cff390942862b48f2348ed52b9b0"
    end
    on_intel do
      url "https://github.com/al-bashkir/duckpond/releases/download/v0.2.2/duckpond-v0.2.2-x86_64-unknown-linux-musl.tar.gz"
      sha256 "d7e4b41da128f48af1e5158ede25fdfb9e82f153ec4dea563316e3dab241333c"
    end
  end

  def install
    bin.install "duckpond"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/duckpond --version")
  end
end
