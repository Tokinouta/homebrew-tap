class Aim < Formula
  desc "CLI tool for installing, integrating, and managing AppImages"
  homepage "https://github.com/Tokinouta/AppImage-Manager"

  # The top-level URL is the x86_64 binary. Keeping it outside `on_linux`
  # means the formula still loads on macOS, where `depends_on :linux` then
  # rejects the install; with the URL only inside `on_linux`, macOS cannot
  # load the formula at all ("formula requires at least a URL").
  url "https://github.com/Tokinouta/AppImage-Manager/releases/download/v0.4.0/aim-v0.4.0-x86_64-unknown-linux-gnu"
  sha256 "6f146695d676f66dae61c16abf5d4a7c213a4103601abb7f54b2cfc2cb0d7ec0"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on :linux

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/Tokinouta/AppImage-Manager/releases/download/v0.4.0/aim-v0.4.0-aarch64-unknown-linux-gnu"
      sha256 "beee01f861c1f50c8a1569ac75c7dd68d2c4b1986af5840de68cc17459d7524e"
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
