# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository purpose

Standard Homebrew third-party tap (`al-bashkir/tools`) shipping seven prebuilt-binary formulae for upstream projects also owned by the same GitHub user:

- `Formula/envio.rb` — Rust CLI from `al-bashkir/envio`. Per-platform tarballs pulled from the upstream `CICD.yml` release assets.
- `Formula/sshelf.rb` — Go TUI from `al-bashkir/sshelf`. Per-platform tarballs pulled from the upstream `release.yml` release assets.
- `Formula/kubegonfig.rb` — Kubernetes-config tool from `al-bashkir/kubegonfig`. Per-platform **bare binaries** (no tarball) pulled from the upstream release assets.
- `Formula/pulp-tui.rb` — Rust TUI for Pulp 3 from `al-bashkir/pulp-tui`. Three tarballs (macOS arm64, Linux arm64 + x86_64 musl); see "pulp-tui specifics".
- `Formula/rustow.rb` — Rust dotfiles manager from `al-bashkir/rustow`. Same three tarball targets as pulp-tui, plus shell completions inside the tarball; see "rustow specifics".
- `Formula/duckpond.rb` — Rust encrypted env-var profile tool from `al-bashkir/duckpond`. Three tarballs (macOS arm64, Linux arm64 + x86_64 musl); see "duckpond specifics".
- `Formula/re-tmux.rb` — Rust port of tmux from `al-bashkir/re-tmux`; the binary is `retmux`. Three tarballs (macOS arm64, Linux arm64 + x86_64 glibc); see "re-tmux specifics".

Users install with `brew install al-bashkir/tools/<formula>`. **No Homebrew bottles, no `brew pr-pull`.** The prebuilt binary downloaded from the upstream release IS the precompiled artifact.

## Common commands

All commands assume Homebrew (Linuxbrew on Linux) is installed and the working directory is the repo root.

### One-time local tap setup (for iterating on formulae)

```bash
TAP_PATH="$(brew --repository)/Library/Taps/al-bashkir/homebrew-tools"
mkdir -p "$(dirname "$TAP_PATH")"
ln -sfn "$PWD" "$TAP_PATH"
brew tap | grep al-bashkir/tools  # verify
```

If a real clone already sits at `$TAP_PATH`, remove it first (`rm -rf "$TAP_PATH"`); `ln -sfn` will not replace a real directory.

### Validate formulae

```bash
brew style Formula/envio.rb
brew style Formula/sshelf.rb
brew audit --strict --new al-bashkir/tools/envio       # use the tap-resolved name, not a path
brew audit --strict --new al-bashkir/tools/sshelf
brew test-bot --only-tap-syntax --tap=al-bashkir/tools  # full sweep CI runs
```

`brew audit` does not accept file paths in recent brew (`>= ~5.x`); pass the `<tap>/<formula>` name instead.

If `brew style`/`brew audit` exit non-zero with `Error: cannot load such file -- bundler` and a backtrace through `Homebrew/utils/gems.rb`, the local `vendor/portable-ruby/current` symlink is stale. Fix with:

```bash
brew vendor-install ruby
```

After that brew uses the freshly installed portable ruby and `brew style` returns `1 file inspected, no offenses detected`.

### Install + run formula tests locally

```bash
brew install al-bashkir/tools/envio
brew test al-bashkir/tools/envio
brew linkage --test al-bashkir/tools/envio   # see "envio linkage caveat" below
brew uninstall envio
```

Install is now a download + extract (seconds), not a compile. There is no `--build-from-source` path — both formulae are binary-only.

### Bumping a formula version

1. Wait for the upstream release CI to finish publishing assets:
   - envio: `al-bashkir/envio` → `.github/workflows/CICD.yml` builds 3 tarballs on tag push.
   - sshelf: `al-bashkir/sshelf` → `.github/workflows/release.yml` builds 4 tarballs on tag push.
   - kubegonfig: `al-bashkir/kubegonfig` builds 4 bare binaries (`kubegonfig-{darwin,linux}-{amd64,arm64}`) plus `.sha256` sidecars on tag push.
2. Fetch each asset and compute SHA256:

   envio (3 SHAs):
   ```bash
   VER=<new>
   for triple in aarch64-apple-darwin aarch64-unknown-linux-gnu x86_64-unknown-linux-gnu; do
     curl -fsSL -o "/tmp/envio-$triple.tgz" \
       "https://github.com/al-bashkir/envio/releases/download/v$VER/envio-v$VER-$triple.tar.gz"
     shasum -a 256 "/tmp/envio-$triple.tgz"
   done
   ```

   sshelf (4 SHAs):
   ```bash
   VER=<new>
   for plat in darwin_arm64 darwin_amd64 linux_arm64 linux_amd64; do
     curl -fsSL -o "/tmp/sshelf-$plat.tgz" \
       "https://github.com/al-bashkir/sshelf/releases/download/v${VER}/sshelf_v${VER}_${plat}.tar.gz"
     shasum -a 256 "/tmp/sshelf-$plat.tgz"
   done
   ```

   kubegonfig (4 SHAs — bare binaries, easiest from the GitHub asset `digest` field, no download):
   ```bash
   VER=<new>
   gh api "repos/al-bashkir/kubegonfig/releases/tags/v${VER}" \
     -q '.assets[] | select(.name | startswith("kubegonfig-") and (endswith(".sha256") | not)) | "\(.name) \(.digest)"'
   ```
3. Edit the formula:
   - **envio**: bump every `v0.6.5` → `v<new>` in URLs (URLs hard-code the version literal because the Rust target triple `url` parses cleanly to a version, so an explicit `version "..."` would be redundant per `brew audit --strict`); replace each `sha256`.
   - **sshelf**: bump every `v0.1.0` → `v<new>` in URLs (URLs hard-code the version literal — brew parses `sshelf_v<X>_<os>_<arch>.tar.gz` cleanly, so an explicit `version "..."` is redundant per `brew audit --strict`); replace each `sha256`.
   - **kubegonfig**: bump every `v0.7` → `v<new>` in URLs (URLs hard-code the version literal — brew scans the version out of the `download/v<X>/` path segment, so an explicit `version "..."` is redundant per `brew audit --strict`); replace each `sha256`.
4. Open a single-commit PR.
5. Wait for `brew test-bot` to pass on `macos-26` and `ubuntu-latest`. `--only-formulae` does a full `brew install` + `brew test` cycle.
6. Merge (regular merge commit or squash — there is no `brew pr-pull` cherry-pick step to worry about anymore).

## Architecture and conventions specific to this tap

### Formula style

All three formulae are **prebuilt-binary installs**. They use per-platform `on_macos` / `on_linux` × `on_arm` / `on_intel` blocks with one `url` + `sha256` pair per supported platform. There is no top-level `url`. Each block points at an upstream release asset.

envio and sshelf ship **tarballs** (brew auto-extracts, `def install` paths are relative to the extracted dir). kubegonfig ships **bare binaries** — brew downloads the raw file with its URL basename and does not extract, so `def install` does `bin.install Dir["kubegonfig-*"].first => "kubegonfig"` to rename the single downloaded file.

None of the three formulae declares `version` — brew scans the version out of the URL for all of them (`envio-v<X>-aarch64-apple-darwin.tar.gz` and `sshelf_v<X>_darwin_arm64.tar.gz` from the filename; `kubegonfig-linux-amd64` from the `download/v<X>/` path segment) and `brew audit --strict` flags an explicit declaration as redundant. To compensate, all three hard-code the version literal in their URLs rather than interpolate `#{version}`. (ssh-tui (sshelf's predecessor) and kubegonfig used to need an explicit `version`; brew's heuristic improved around brew 6.0.19 and the declarations turned into audit failures — both dropped alongside the ssh-tui v1.3.3 bump.)

### Platform matrix

| Formula    | macOS arm64 | macOS x86_64 | Linux x86_64 | Linux arm64 |
|------------|-------------|--------------|--------------|-------------|
| envio      | yes         | **no**       | yes          | yes         |
| sshelf     | yes         | yes          | yes          | yes         |
| kubegonfig | yes         | yes          | yes          | yes         |
| pulp-tui   | yes         | **no**       | yes          | yes         |
| rustow     | yes         | **no**       | yes          | yes         |
| duckpond   | yes         | **no**       | yes          | yes         |
| re-tmux    | yes         | **no**       | yes          | yes         |

envio macOS Intel is intentionally unsupported — upstream `CICD.yml` does not build that target. The formula declares `depends_on arch: :arm64` inside `on_macos do ... end`, so brew refuses the install on x86_64-apple-darwin before fetching anything. The `on_intel` block inside `on_macos` exists only as a syntax stub (reuses the arm64 URL) because `brew test-bot --only-tap-syntax` iterates every macOS version, including Intel-only ones, and a missing URL would fail tap-syntax with `formula requires at least a URL`. The arch dep gates real installs; the stub URL is never fetched. Once upstream CI starts producing an `x86_64-apple-darwin` asset, drop `depends_on arch: :arm64` and replace the stub URL/sha256 with the real ones.

### envio dep stack

envio (Rust) dynamic-links system `gpgme` and `libgpg-error`. Where those libraries come from depends on the OS:

- **macOS**: the upstream `CICD.yml` build job runs on a `macos-14` runner and installs `gpgme` via Homebrew before compiling. The resulting binary links Homebrew paths, so the formula declares both deps inside `on_macos do ... end`:

```ruby
on_macos do
  depends_on "gpgme"
  depends_on "libgpg-error"
  on_arm do
    url "https://github.com/al-bashkir/envio/releases/download/v0.6.5/envio-v0.6.5-aarch64-apple-darwin.tar.gz"
    sha256 "..."
  end
end
```
- **Linux**: the upstream `CICD.yml` build job uses `cross` with `aarch64-unknown-linux-gnu` / `x86_64-unknown-linux-gnu` targets. The container's apt-installed `libgpgme11` / `libgpg-error0` are linked in. The resulting binaries reference system `/lib64/lib{gpgme,gpg-error}.so` paths. Declaring `depends_on "gpgme"` on Linux would not help (the binary does not look in Homebrew's prefix anyway) and would pull in ~40 transitive Homebrew packages for nothing. Instead, Linux users need their distro's gpgme installed:
  - Debian/Ubuntu: `apt install libgpgme11 libgpg-error0`
  - Fedora/RHEL: `dnf install gpgme libgpg-error`
  - Arch: `pacman -S gpgme libgpg-error`

This means `brew linkage --test al-bashkir/tools/envio` on Linux always reports "Unwanted system libraries" for the two GPG libs. **This is expected and known**, and `brew test-bot` does not promote the warning to a failure for non-bottled, non-new formulae (`test_bot/formulae.rb` sets `ignore_failures = !new_formula && !bottled_on_current_version`). The PR check stays green; the warning is informational.

`pkgconf` and `rust` are **not** build deps anymore — prebuilt binaries do not need a Rust toolchain at install time.

### sshelf specifics

- `go` is **not** a build dep — the formula installs a prebuilt binary.
- sshelf has **no `--version` flag** — its CLI is subcommand-based and never prints a version. The `test do` block asserts the binary exists and is executable instead of pattern-matching version output.
- Shell completions are emitted at install time via `generate_completions_from_executable(bin/"sshelf", "completion", shells: [:bash, :zsh])`. Upstream supports only bash + zsh; do not add fish/powershell to the `shells:` list.
- Renamed from `ssh-tui` (upstream `al-bashkir/ssh-tui` → `al-bashkir/sshelf`). `formula_renames.json` maps `ssh-tui` → `sshelf`, so `brew update` migrates existing `ssh-tui` installs. Keep that file.
- Upstream `release.yml` tarballs ship only the bare binary — no man page, no LICENSE inside the tarball. License metadata stays on the formula.

### envio specifics

- The version subcommand is `envio version` (not `envio --version`). The `test do` block uses the subcommand form.
- envio's upstream `CICD.yml` builds the binary, strips it, then bundles it with `envio.1`, `autocomplete/envio.bash`, `autocomplete/envio.fish`, `autocomplete/_envio`, `autocomplete/_envio.ps1`, plus README and both LICENSE files into the release tarball. The formula installs the bash/fish/zsh completions and the man page; PowerShell is intentionally skipped.
- The tarball has a single top-level directory `envio-v<X>-<triple>/`. Homebrew's stage logic cd's into it automatically — `def install` paths are relative to that directory.

### kubegonfig specifics

- Upstream ships **bare binaries**, not tarballs: `kubegonfig-darwin-arm64`, `kubegonfig-darwin-amd64`, `kubegonfig-linux-arm64`, `kubegonfig-linux-amd64`, each with a `.sha256` sidecar. brew does not extract a bare binary — it lands in the build dir under its URL basename. `def install` uses `bin.install Dir["kubegonfig-*"].first => "kubegonfig"` to rename it; `bin.install` also chmods it executable.
- License is **AGPL-3.0** → formula declares `license "AGPL-3.0-only"`.
- All 4 platforms supported (no Intel-macOS gap like envio).
- No explicit `version "..."` — the bare-binary filenames carry no version, but brew scans it from the `download/v<X>/` URL path segment, so a declaration audits as redundant. URLs hard-code the version literal.
- Shell completions are emitted at install time via `generate_completions_from_executable(bin/"kubegonfig", "completion", shells: [:bash, :zsh])`. Upstream supports `kubegonfig completion bash|zsh` only — do not add fish/powershell. This runs the binary, so it only exercises on a real `brew install`, not `brew style`/`audit`.
- SHA256s are easiest taken from the GitHub asset `digest` field (`gh api .../releases/tags/v<X>`), no download needed.

### pulp-tui specifics

- Upstream ships three tarballs: `pulp-tui-v<X>-aarch64-apple-darwin.tar.gz`, `pulp-tui-v<X>-aarch64-unknown-linux-musl.tar.gz` and `pulp-tui-v<X>-x86_64-unknown-linux-musl.tar.gz` (Linux arm64 added in v0.1.1). Each holds only the bare `pulp-tui` binary at the tarball root (no dir, no man page, no completions). The Linux binaries are static musl — no runtime deps.
- One platform gap, same pattern as envio macOS Intel: `depends_on arch: :arm64` inside `on_macos`. The `on_macos > on_intel` block is a syntax stub that reuses the arm64 URL. When upstream adds `x86_64-apple-darwin`, replace the stub URL/sha256 and drop the arch dep.
- License **Apache-2.0**. No `version` declaration — brew parses it from the filename. URLs hard-code the version literal.
- `pulp-tui --version` prints `pulp-tui v<X>`; the `test do` block matches on it. There is no completion subcommand.
- SHA256s come from the GitHub asset `digest` field, same as kubegonfig.

### rustow specifics

- Upstream ships three tarballs: `rustow-v<X>-{aarch64-apple-darwin,aarch64-unknown-linux-musl,x86_64-unknown-linux-musl}.tar.gz` (plus `SHA256SUMS`). Each has one top-level dir `rustow-v<X>-<triple>/` with the `rustow` binary, `README.md`, `LICENSE` and `completions/{rustow.bash,rustow.fish,_rustow}`. No man page.
- Completions are **not** generated at install time. The formula copies the prebuilt files from `completions/` (same approach as envio). Do not switch to `generate_completions_from_executable` unless upstream drops them from the tarball.
- Same platform gap and stub pattern as pulp-tui: `depends_on arch: :arm64` inside `on_macos`, `on_macos > on_intel` reuses the arm64 URL.
- No runtime deps: Linux binaries are static musl; the macOS binary links only system `libSystem` and `libiconv`.
- License **MIT**. No `version` declaration — brew parses it from the filename. URLs hard-code the version literal.
- `rustow --version` prints `rustow <X>` (no `v`); the `test do` block matches on it.
- SHA256s come from the GitHub asset `digest` field, same as kubegonfig.
- The `release` skill handles pulp-tui, rustow, duckpond and re-tmux with one shared fetch/edit section, because all four have the same release shape. Only the asset names differ; the skill's `trio_asset` function maps formula + platform slot (`mac-arm`, `linux-arm`, `linux-intel`) to the file name.

### duckpond specifics

- Upstream ships three tarballs: `duckpond-v<X>-{aarch64-apple-darwin,aarch64-unknown-linux-musl,x86_64-unknown-linux-musl}.tar.gz` (plus `SHA256SUMS`; Linux arm64 added in v0.1.2). Each has one top-level dir `duckpond-v<X>-<triple>/` with the `duckpond` binary, `README.md` and `LICENSE`. No man page, no completion files.
- One platform gap, same pattern as pulp-tui: `depends_on arch: :arm64` inside `on_macos`. The `on_macos > on_intel` block is a syntax stub that reuses the arm64 URL. When upstream adds `x86_64-apple-darwin`, replace the stub URL/sha256 and drop the arch dep.
- No completions in the formula. `duckpond init <bash|zsh|fish>` prints a shell wrapper function **and** completion together, so it is not a plain completion script and must not go through `generate_completions_from_executable`. Users add `eval "$(duckpond init zsh)"` to their shell rc.
- GPG profiles need `gpg` on `PATH`; age passphrase profiles do not. No `depends_on "gnupg"` — it is optional, same reasoning as envio on Linux. Linux binary is static musl.
- License **MIT**. No `version` declaration. URLs hard-code the version literal.
- `duckpond --version` prints `duckpond <X>` (no `v`); the `test do` block matches on it.
- SHA256s come from the GitHub asset `digest` field. The `release` skill handles duckpond in the shared pulp-tui/rustow fetch/edit sections (same release shape).

### re-tmux specifics

- Formula name is `re-tmux` (the repo name, like every other formula here); the binary, the Cargo package and the asset names are `retmux`. `def install` does `bin.install "retmux"`.
- Upstream ships three tarballs: `retmux-v<X>-{aarch64-macos,aarch64-linux,x86_64-linux}.tar.gz` (plus `SHA256SUMS`). The target names are **not** Rust triples, unlike pulp-tui/rustow/duckpond. Each has one top-level dir `retmux-v<X>-<target>/` with `retmux`, `README.md`, `CHANGELOG.md` and `COPYING`. No man page, no completion files.
- One platform gap, same pattern as duckpond: `depends_on arch: :arm64` inside `on_macos`; `on_macos > on_intel` is a stub that reuses the arm64 URL.
- Linux binaries are **glibc, not musl**. Since v0.2.1 upstream builds them with `--features static`, so libevent is linked in and the only runtime deps are `libc` and `libgcc_s`. v0.1.0 linked system `libevent_core-2.1.so.7` dynamically and was not shipped for that reason: brew does not patch the RPATH of prebuilt binaries on Linux, so `depends_on "libevent"` cannot fix it. On a bump, check `readelf -d retmux | grep NEEDED` on a Linux tarball; a `libevent` line means upstream regressed.
- Linux glibc floor is **2.38** (`strlcpy`, `__isoc23_*`), because upstream builds on Ubuntu 24.04. The `GLIBC_2.39` refs (`pidfd_spawnp`, `pidfd_getpid`) are weak, from Rust std. Ubuntu 22.04, Debian 12 and RHEL 9 cannot run it. The CI container `ghcr.io/homebrew/brew:main` is Ubuntu 24.04, so CI does not catch a higher floor.
- macOS binary links libevent statically; it needs only system `libSystem` and `libiconv`.
- License **ISC** (`Cargo.toml`; `COPYING` is the tmux ISC text, so GitHub shows `NOASSERTION`). No `version` declaration — brew parses it from the filename. URLs hard-code the version literal.
- `retmux -V` prints the tmux version it matches (`tmux 3.8`), not the retmux version. The `test do` block matches `tmux` only.
- SHA256s come from the GitHub asset `digest` field. The `release` skill handles re-tmux in the shared pulp-tui/rustow/duckpond sections.

### CI workflows

- `.github/workflows/tests.yml` runs `brew test-bot` on push to `main` and on every PR. Matrix: `macos-26` and `ubuntu-latest` (in `ghcr.io/homebrew/brew:main` container). On PRs it also runs `--only-formulae` (full install + `brew test`). No bottle artifacts are produced and no upload-artifact step exists.
- There is **no** `publish.yml` workflow. The `pr-pull` label has no effect.

### Spec / plan documents (for Claude Code workflows)

Do **not** write spec or plan markdown files inside this repo. `brew style --tap` runs RuboCop with `rubocop-md` against every `*.md` file in the tap and tap-level `.rubocop.yml` excludes are ignored because brew passes file lists explicitly. Even one `.md` under `docs/` breaks `brew test-bot --only-tap-syntax`.

Use `~/.claude/projects/-home-bashkir-Projects-GITHUB-al-bashkir-homebrew-tools/specs/` and `.../plans/` instead — outside the tap working tree.
