# Homebrew Tap Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Publish a public Homebrew tap containing a Linux-only formula for `aim`.

**Architecture:** Keep the tap in its own `Tokinouta/homebrew-tap` repository. The formula builds `aim` from the existing `v0.2.0` source tag, while README instructions and Linux CI explain and verify the supported install path.

**Tech Stack:** Homebrew Formula DSL, Rust/Cargo, GitHub Actions, GitHub CLI (`gh`).

**Spec:** `docs/superpowers/specs/2026-12-09-homebrew-tap-design.md`

## Global Constraints

- The public tap repository is `Tokinouta/homebrew-tap`.
- The initial formula is `Formula/aim.rb` and is Linux-only.
- The formula builds from `Tokinouta/AppImage-Manager` tag `v0.2.0`, pinned by SHA-256.
- Rust is a build dependency; no bottles or prebuilt binaries are introduced.
- The tap must be usable from both macOS and Linux; `aim` itself must not install on macOS.
- Linux CI must build and install `aim`, run `brew test aim`, and verify `aim --help`.

## Review Focus

- **macOS install attempt:** Homebrew rejects the Linux-only formula; verify the declared Linux restriction with a macOS Homebrew install attempt.
- **Source archive integrity:** The checksum matches the `v0.2.0` archive; verify with `brew fetch`.
- **Rust edition compatibility:** The build uses a Rust toolchain supporting edition 2024; verify by building on Linux CI.
- **Installed CLI entry point:** The installed `aim` binary responds to `--help`; verify in the formula test and Linux CI.
- **Publication target and visibility:** The remote is the intended public `Tokinouta/homebrew-tap`; verify with `gh repo view` after creation.

---

### Task 1: Add the Linux-only `aim` formula

**Files:**
- Create: `Formula/aim.rb`

**Interfaces:**
- Consumes: `Tokinouta/AppImage-Manager` source archive at tag `v0.2.0`.
- Produces: Homebrew formula `aim`, buildable on Linux and explicitly unavailable on macOS.

- [ ] **Step 1: Calculate the pinned source archive checksum**

Run:

```sh
curl -L https://github.com/Tokinouta/AppImage-Manager/archive/refs/tags/v0.2.0.tar.gz | shasum -a 256
```

Record the 64-character digest for the formula's `sha256` field.

- [ ] **Step 2: Define `Formula/aim.rb`**

Define `Aim < Formula` with the upstream description and homepage, the `v0.2.0` source archive and checksum, license `any_of: ["MIT", "Apache-2.0"]`, `depends_on "rust" => :build`, then `depends_on :linux` in that order. In `install`, run Cargo with `--locked`, `--path .`, and `--root prefix`. Add a `test do` block that asserts `#{bin}/aim --help` contains `Usage:`.

- [ ] **Step 3: Verify formula syntax and style**

Run:

```sh
ruby -c Formula/aim.rb
HOMEBREW_NO_AUTO_UPDATE=1 brew style Formula/aim.rb
```

Expected: Ruby syntax and Homebrew style checks pass. Homebrew 7.0.20 no longer accepts formula file paths for `brew audit` or `brew install`; named-tap audit, source fetch, and the macOS unsupported-platform check are performed after registering the formula in a tap.

- [ ] **Step 4: Commit the formula**

```sh
git add Formula/aim.rb
git commit -m "feat: add Linux Homebrew formula for aim"
```

### Task 2: Document installation and add Linux CI

**Files:**
- Create: `README.md`
- Create: `.github/workflows/test.yml`

**Interfaces:**
- Consumes: formula `Formula/aim.rb` from Task 1.
- Produces: user-facing install instructions and automated Linux formula validation.

- [ ] **Step 1: Write tap usage and platform documentation**

In `README.md`, document `brew tap tokinouta/tap` followed by `brew install aim`. State that the tap can be added on macOS and Linux, but `aim` supports Linux only; mention that future macOS tools can be added as separate formulas.

- [ ] **Step 2: Add the Ubuntu formula workflow**

Create a GitHub Actions workflow triggered on pushes and pull requests. On `ubuntu-latest`, use the Homebrew setup action pinned to its verified release commit `1f8e202ffddf94def7f42f6fa3a482e821489f9c` (which checks out the repository's tap), run `brew audit --strict --online --tap=tokinouta/tap aim`, install `aim` from source, run `brew test aim`, and verify `aim --help` succeeds. Grant only read access to repository contents.

- [ ] **Step 3: Review the workflow and README against the spec**

Check the workflow triggers, Ubuntu runner, Homebrew tap setup, named-formula audit and source-build install, formula test, and CLI smoke test. Confirm the README commands and Linux-only note match the formula.

- [ ] **Step 4: Commit documentation and CI**

```sh
git add README.md .github/workflows/test.yml
git commit -m "ci: test the aim formula on Linux"
```

### Task 3: Create and publish the tap repository

**Files:**
- Remote repository: `Tokinouta/homebrew-tap`

**Interfaces:**
- Consumes: locally committed tap formula, README, workflow, and design spec.
- Produces: public GitHub tap accessible as `tokinouta/tap`.

- [ ] **Step 1: Confirm the target repository is still absent**

Run:

```sh
gh repo view Tokinouta/homebrew-tap
```

Expected: GitHub reports that the repository does not exist. If it now exists, stop before creating or pushing and inspect its contents.

- [ ] **Step 2: Create the public repository and push the current branch**

Run:

```sh
gh repo create Tokinouta/homebrew-tap --public --source=. --remote=origin --push
```

- [ ] **Step 3: Verify the public remote and pushed branch**

Run:

```sh
gh repo view Tokinouta/homebrew-tap --json name,url,visibility,defaultBranchRef
git ls-remote origin HEAD
```

Expected: repository name is `homebrew-tap`, visibility is `PUBLIC`, default branch is `main`, and the remote HEAD resolves to the pushed local commit.

- [ ] **Step 4: Validate the published formula through Homebrew**

Run:

```sh
HOMEBREW_NO_AUTO_UPDATE=1 brew tap tokinouta/tap
HOMEBREW_NO_AUTO_UPDATE=1 brew audit --strict --online --tap=tokinouta/tap aim
HOMEBREW_NO_AUTO_UPDATE=1 brew fetch --force --build-from-source tokinouta/tap/aim
HOMEBREW_NO_AUTO_UPDATE=1 brew install --dry-run --build-from-source tokinouta/tap/aim
```

Expected: audit and source fetch succeed with the pinned checksum; the dry-run install on macOS is rejected because `aim` requires Linux.

- [ ] **Step 5: Verify the GitHub Actions run**

Run:

```sh
gh run list --repo Tokinouta/homebrew-tap --workflow test.yml --limit 1 --json databaseId,status,conclusion
gh run watch <run-id> --repo Tokinouta/homebrew-tap --exit-status
```

Expected: the push-triggered workflow completes successfully, including the Linux source build, formula test, and CLI smoke test.
