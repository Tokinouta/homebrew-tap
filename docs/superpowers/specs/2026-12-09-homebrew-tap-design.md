# Homebrew Tap for Tokinouta Tools

## Goal

Publish Tokinouta's tools through a Homebrew tap that Homebrew users can add
on both macOS and Linux. The initial formula is for `aim`
([AppImage-Manager](https://github.com/Tokinouta/AppImage-Manager)), a Linux-only
Rust CLI for managing AppImages. The tap should be straightforward to extend
with formulas for future macOS tools.

## Repository and user experience

Create a public GitHub repository named `Tokinouta/homebrew-tap`, using the
currently empty `brew-source` directory as its working tree. The repository
will contain:

- `Formula/aim.rb`: the Homebrew formula for `aim`.
- `README.md`: tap and install instructions, plus the supported-platform note.
- A GitHub Actions workflow that exercises the formula on Linux.

The initial installation instructions will be:

```sh
brew tap tokinouta/tap
brew install aim
```

Homebrew taps work on both macOS and Linux, but formula support is
platform-specific. `aim` must be marked Linux-only; macOS users may add the tap,
but Homebrew must refuse to install this formula there. Future macOS tools can
be added as separate formulae in this same tap.

## Formula and source

The formula will build from the public `AppImage-Manager` source repository,
initially at the existing `v0.2.0` tag. It will pin the source archive with its
SHA-256 checksum and declare Rust as a build dependency. Homebrew will build the
program locally rather than downloading prebuilt release binaries.

Future version updates will be explicit formula changes that update the source
tag and checksum. Automated formula updates, bottles, and a binary release
pipeline are out of scope for this first version.

## Validation

The Linux CI workflow will install Homebrew, build and install the formula, run
`brew test aim`, and verify that `aim --help` succeeds. The formula should also
be checked for correct platform restrictions and source checksum.

## Out of scope

- Making `aim` available on macOS.
- Adding formulas for tools other than `aim` in the initial tap.
- Publishing or changing the AppImage-Manager source repository.
- Building or distributing precompiled binaries or Homebrew bottles.
- Automatically tracking new upstream tags.
