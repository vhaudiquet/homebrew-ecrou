# The formula lives in the repo and ships through the
# vhaudiquet/homebrew-ecrou tap. The release tarball carries the engine
# (libkrun and libkrunfw) in lib/ecrou, so the formula needs no tap
# dependency and no e2fsprogs: the image builder is in the binary.
class Ecrou < Formula
  desc "a small microVM runtime based on libkrun"
  homepage "https://github.com/vhaudiquet/ecrou"
  url "https://github.com/vhaudiquet/ecrou/releases/download/v0.3.1/ecrou-v0.3.1-darwin-arm64.tar.gz"
  sha256 "3f0288c633f5292d48c8c3335e004b0fbc3d983604fa71bf46a90324222f4617"
  license "MIT"

  # libkrun's Hypervisor.framework backend is arm64-only upstream.
  depends_on arch: :arm64

  def install
    # CI signed the binary with the hypervisor entitlement (a hard
    # requirement on current macOS, the same one krunkit's formula
    # signs for); a rebuild here would strip the signature, so the
    # release tarball's binary is poured as-is.
    bin.install "bin/ecrou"
    # The binary looks for the engine next to itself: bin/../lib/ecrou.
    (lib/"ecrou").install Dir["lib/ecrou/*"]
    doc.install Dir["share/doc/ecrou/*"]
  end

  def caveats
    <<~EOS
      The binary is ad-hoc signed with the com.apple.security.hypervisor
      entitlement. Rebuilding from source (cargo) requires re-signing:
        codesign --force --sign - --entitlements packaging/homebrew/ecrou.entitlements target/release/ecrou
      `ecrou probe` reports this when the entitlement is missing.
    EOS
  end

  test do
    system bin/"ecrou", "probe"
    output = shell_output("#{bin}/ecrou run --quiet alpine -- uname -r").strip
    assert_match(/\d+\.\d+/, output)
  end
end
