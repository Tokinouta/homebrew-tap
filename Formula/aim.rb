class Aim < Formula
  desc "CLI tool for installing, integrating, and managing AppImages"
  homepage "https://github.com/Tokinouta/AppImage-Manager"
  url "https://github.com/Tokinouta/AppImage-Manager/archive/refs/tags/v0.4.0.tar.gz"
  sha256 "38a895a64ff02147f229e6b39906c8b62d812995d20b8bc896effcb0b71a41bb"
  license any_of: ["MIT", "Apache-2.0"]

  depends_on "rust" => :build
  depends_on :linux

  def install
    system "cargo", "install", "--locked", "--path", ".", "--root", prefix
  end

  test do
    assert_match "Usage:", shell_output("#{bin}/aim --help")
  end
end
