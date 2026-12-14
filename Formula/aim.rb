class Aim < Formula
  desc "CLI tool for installing, integrating, and managing AppImages"
  homepage "https://github.com/Tokinouta/AppImage-Manager"

  # The top-level URL is the x86_64 binary. Keeping it outside `on_linux`
  # means the formula still loads on macOS, where `depends_on :linux` then
  # rejects the install; with the URL only inside `on_linux`, macOS cannot
  # load the formula at all ("formula requires at least a URL").
  url "https://github.com/Tokinouta/AppImage-Manager/releases/download/v0.4.1/aim-v0.4.1-x86_64-unknown-linux-gnu"
  sha256 "a7843bcdf6251f8a5a2fd20609083e55d7b7d4dc97f91038113dbef7d6f1396a"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on :linux

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/Tokinouta/AppImage-Manager/releases/download/v0.4.1/aim-v0.4.1-aarch64-unknown-linux-gnu"
      sha256 "0ff82b5ae56c99f04b8c91a33120867e35cedabf9ff26837240591045cf104c3"
    end
  end

  def install
    target = Hardware::CPU.arm? ? "aarch64" : "x86_64"
    bin.install "aim-v#{version}-#{target}-unknown-linux-gnu" => "aim"
    chmod 0755, bin/"aim"
  end

  test do
    assert_match "Usage:", shell_output("#{bin}/aim --help")
  end
end
