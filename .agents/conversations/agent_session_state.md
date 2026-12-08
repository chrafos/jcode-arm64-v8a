# Session State: Android arm64 Build

- **Date**: 2026-12-09
- **Target**: `aarch64-linux-android` (arm64-v8a) for Termux
- **Upstream Synced**: `v1.5.0` (`43f7e2e9a` on `1jehuang/jcode` `master`)
- **Workflow**: `.github/workflows/android-release.yml`
- **Latest Successful Run**: Run `48146083243` — `success` on commit `f033f88e6`
- **Version Naming**: Matches upstream `Cargo.toml` (`v1.5.0`, `JCODE_RELEASE_BUILD=1`, `JCODE_BUILD_SEMVER=vX.Y.Z`, release tag/title `vX.Y.Z`) without altering existing GitHub tags (`5d55618a8` `[skip ci]`)
- **Artifact**: `jcode-arm64-v8a` (artifact size: `39.26 MB` containing `jcode` + `install.sh`; zip release created on `schedule` / `workflow_dispatch` / `v*` tag runs using upstream `vX.Y.Z` tag/name)
- **Status**: Completed & Verified on Termux (`v1.5.0`)

## Problem & Solution Log:

1. **GitHub Authentication & Git Push**:
   - Windows Git (`C:\Program Files\Git\cmd\git.exe`) handles HTTPS push via Windows Git Credential Manager (`msys2` git lacks credential manager on `PATH`).
   - `.jcode/mcp.json` no longer has a `github` MCP server configured (active MCPs: `jcodemunch`, `fastsh`, `jcode-extras`, `browser`, `context7`).

2. **Upstream Sync Overwrite Loop**:
   - Step 3 was running `git merge upstream/master -X ours` on every push, overwriting patches.
   - Added `if: github.event_name == 'schedule' || github.event_name == 'workflow_dispatch'` to prevent push overwrites (`9e09a0c`).

3. **Toolchain Path Resolution**:
   - Fixed linker and env variables in workflow to point to detected NDK toolchain (`$TOOLCHAIN/bin/aarch64-linux-android24-clang`).

4. **Ratatui Dependency Version Conflicts in Vendored Crates**:
   - `vendor/ratatui-jcode/ratatui-core/Cargo.toml`: Bumped to `0.1.2` (`8fab949`).
   - `vendor/ratatui-jcode/ratatui-widgets/Cargo.toml`: Bumped to `0.3.2` (`3b3362b`).

5. **Binary Size Optimization (113 MB -> 37 MB zipped / ~80 MB binary)**:
   - Upstream default profile used `codegen-units = 256` and `opt-level = 1`.
   - Updated `Cargo.toml` `[profile.release-lto]` with `opt-level = 3`, `codegen-units = 1`, `lto = "thin"`, `panic = "abort"`, and `strip = true`.
   - Updated `.github/workflows/android-release.yml` to build with `--profile release-lto` (`e080ca4`).
   - Run 12 completed successfully in 7m 25s, outputting 37.3 MB zipped artifact.

6. **Workflow Auto-Adaptation and Run Pruning**:
   - Added dependency version auto-adaptation step in CI to sync vendored patch versions when upstream dependencies update.
   - Added run pruning step with `actions: write` using standard `GITHUB_TOKEN` to remove old testing runs while preserving the latest successful run (`948e0bd`).
   - Zero custom secret keys or personal access tokens embedded in repository or workflow.

7. **Default Branch Alignment & Single Branch Maintenance**:
   - Consolidated repository to single branch `master`.
   - Deleted `main` branch locally and remotely (`git push origin --delete main`).
   - Preserved Android release workflow (`.github/workflows/android-release.yml`) and patches on `master`.

8. **Local Build Cleanup**:
   - Cleaned intermediate build artifacts (`target/`, `dist/`, `job.log`).
   - Reclaimed ~12.5 GB disk space while preserving source code and config.

9. **Upstream v1.1.0 Sync & GitHub Actions Build (2026-11-23)**:
   - Fetched `upstream` (`https://github.com/1jehuang/jcode.git`) and merged `upstream/master` (`9991542cc`, tag `v1.1.0`) using `--allow-unrelated-histories -X theirs` (fork root commit `cf4903bf6` had no common git ancestor with upstream history).
   - Removed upstream `Cargo.lock` (gitignored on fork) and `crates/jcode-app-core/src/server/swarm_cascade_tests.rs` (deleted upstream in `598bc8eda`), and resolved mode-only conflicts on `scripts/` and `tests/`.
   - Preserved all Android fork patches: `Cargo.toml` (`ratatui = "=0.30.0"`, `release-lto` size optimizations, `arboard` vendor patch), `.cargo/config.toml`, `.gitignore`, `crates/jcode-codemode/` (`android` target guard), `crates/jcode-notify-email/Cargo.toml` (`rustls-tls`), `vendor/ratatui-jcode/` (`0.1.2` / `0.3.2`), `vendor/arboard/`, and `.github/workflows/android-release.yml`.
   - Verified `cargo tree --target aarch64-linux-android` resolved cleanly and pushed `35933244a` to `origin/master`.
   - GitHub Actions Run 20 (`45090329862`) compiled `jcode` v1.1.0 for `aarch64-linux-android` and uploaded artifact `jcode-arm64-v8a` (ID `14781378075`, 37.80 MB).

10. **Upstream v1.5.0 Sync & Cron Workflow Fix (2026-12-09)**:
   - Merged `upstream/master` (`43f7e2e9a`, `v1.5.0-1-g43f7e2e9a`) into fork `master`, kept `Cargo.lock` removed and all Android fork patches intact.
   - Added Android `loadavg_1m()` implementation in `crates/jcode-sys/src/unix_io.rs` reading `/proc/loadavg` because bionic `libc` lacks `getloadavg`.
   - Fixed failing fork cron workflows:
     - `.github/workflows/cloud-acceptance.yml`: added `if: github.repository == '1jehuang/jcode'` to skip daily scheduled upstream acceptance runs on fork.
     - `.github/workflows/freebsd-smoke.yml`: added `if: github.repository == '1jehuang/jcode'` to skip weekly FreeBSD VM smoke runs on fork.
     - `.github/workflows/android-release.yml`: fixed upstream merge conflict handling (`-X theirs` with explicit `--ours` checkout for Android patches and `Cargo.lock` removal), cleared `CARGO_BUILD_RUSTC_WRAPPER`, scoped run pruning to `.github/workflows/android-release.yml`, and enabled `Create GitHub Release` on `schedule` runs using tag `latest`.
   - Pushed `fde85a5bc` to `origin/master` (`chrafos/jcode-arm64-v8a`). GitHub Actions Run 23 (`48141767667`) succeeded in 14m 58s and uploaded artifact `jcode-arm64-v8a` (37.4 MB).

11. **Scheduled Sync Hardening & Termux Installer Bundle (2026-12-09)**:
   - Hardened `.github/workflows/android-release.yml` scheduled/dispatch upstream sync (`a0e1410ce`) to commit `Cargo.lock` removal after clean merges, restore `arboard = { path = "vendor/arboard" }` in `Cargo.toml` if overwritten, and push merged state back to `origin/master`.
   - Added `scripts/install_termux.sh` and updated `.github/workflows/android-release.yml` (`f033f88e6`) to package `jcode` + `install.sh` inside `dist/jcode-arm64-v8a.zip` (and keep `scripts/install_termux.sh` in `--ours` conflict checkout list).
   - GitHub Actions run `48146083243` succeeded on `f033f88e6` (`39.26 MB` artifact `jcode-arm64-v8a`).

12. **Upstream Version Naming Alignment & Termux Verification (2026-12-09)**:
   - Updated `.github/workflows/android-release.yml` (`5d55618a8` `[skip ci]`) to export `JCODE_RELEASE_BUILD=1` and `JCODE_BUILD_SEMVER=v<Cargo.toml version>`, and publish GitHub Releases using `tag_name: vX.Y.Z` and `name: vX.Y.Z` matching upstream `1jehuang/jcode` without altering existing repo tags.
   - Confirmed Termux install of run `48146083243` artifact succeeded after extracting into `$HOME`, setting `chmod +x jcode install.sh`, and running `sh install.sh` (avoids `/sdcard` `noexec` permission denied).
   - Exact Termux install one-liner for CI artifact zip: `mkdir -p ~/jcode-tmp && unzip /sdcard/Download/jcode-arm64-v8a.zip -d ~/jcode-tmp && cd ~/jcode-tmp && chmod +x jcode install.sh && sh install.sh` (note: `upload-artifact@v4` strips `+x` bit when downloading workflow artifact zip).
   - Pending (deferred by user): trigger build/release on next sync (`schedule` / `workflow_dispatch`, no manual CI trigger now) or add `github.repository == '1jehuang/jcode'` guard to `.github/workflows/ci.yml` to silence red desktop CI checks on fork pushes.
