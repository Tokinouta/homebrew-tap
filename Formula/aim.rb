class Aim < Formula
  desc "CLI tool for installing, integrating, and managing AppImages"
  homepage "https://github.com/Tokinouta/AppImage-Manager"
  url "https://github.com/Tokinouta/AppImage-Manager/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "005e5ecdf2c5d10870b271aa2d8d5b5e3945750c2285a5d6eb6a73ac539b79e5"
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
