# Session State: Android arm64 Build

- **Date**: 2026-11-23
- **Target**: `aarch64-linux-android` (arm64-v8a) for Termux
- **Upstream Synced**: `v1.1.0` (`9991542cc` on `1jehuang/jcode` `master`)
- **Workflow**: `.github/workflows/android-release.yml`
- **Latest Successful Run**: Run 12 (`44483022870`) (pre-v1.1.0); updating to v1.1.0 via GitHub Actions
- **Artifact**: `jcode-arm64-v8a`
- **Status**: Synced to upstream v1.1.0, building via GitHub Actions

## Problem & Solution Log:

1. **GitHub MCP Authentication**:
   - Token configured in `C:\Users\mocri\.jcode\mcp.json` under `github` server env (`GITHUB_PERSONAL_ACCESS_TOKEN`).
   - GitHub MCP tools operational.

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
