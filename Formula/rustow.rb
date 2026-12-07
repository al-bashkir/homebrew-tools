class Rustow < Formula
  desc "Flat-repository dotfiles manager with templates and age/GPG secrets"
  homepage "https://github.com/al-bashkir/rustow"
  license "MIT"

  # Upstream ships no x86_64-apple-darwin asset. The arch dep makes brew refuse
  # macOS Intel before any fetch. The on_intel stub reuses the arm64 URL only so
  # the formula passes the tap-syntax check on every runner. Replace the stub
  # with a real URL and drop the arch dep once upstream builds that target.
  on_macos do
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/al-bashkir/rustow/releases/download/v0.12.0/rustow-v0.12.0-aarch64-apple-darwin.tar.gz"
      sha256 "43260750e42993167ea6a1b862b0687d3a7d786dc59dd35968a2ddb9ad057fa5"
    end
    on_intel do
      url "https://github.com/al-bashkir/rustow/releases/download/v0.12.0/rustow-v0.12.0-aarch64-apple-darwin.tar.gz"
      sha256 "43260750e42993167ea6a1b862b0687d3a7d786dc59dd35968a2ddb9ad057fa5"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/al-bashkir/rustow/releases/download/v0.12.0/rustow-v0.12.0-aarch64-unknown-linux-musl.tar.gz"
      sha256 "2fb8709adae3317c01ac7dd106a444d29e979cd9a814da53bb9deaaa21eae8f3"
    end
    on_intel do
      url "https://github.com/al-bashkir/rustow/releases/download/v0.12.0/rustow-v0.12.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "455b502d8501dd13447649865ed43d15b49e3c5bc2b5cb65f5c56322ed765e8a"
    end
  end

  def install
    bin.install "rustow"
    bash_completion.install "completions/rustow.bash" => "rustow"
    fish_completion.install "completions/rustow.fish"
    zsh_completion.install  "completions/_rustow"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rustow --version")
  end
end
