class LensScan < Formula
  desc "Google Lens OCR and translation from the command-line"
  homepage "https://github.com/bropines/chrome-lens-py"
  license "MIT"

  # The prebuilt standalone folder rather than a source build: Nuitka has
  # compiled the imports away, so it starts in about 200 ms against 500 ms from
  # source, and nothing here depends on whichever Python Homebrew happens to
  # have installed. The archives are ad-hoc signed, so Gatekeeper is content.
  on_macos do
    on_arm do
      url "https://github.com/bropines/chrome-lens-py/releases/download/v4.1.0/lens_scan-macos-arm64.zip"
      sha256 "908833cc2afbd0e8f4a1f477d836da030b602db421593d748e3885f31d350ad4"
    end
    on_intel do
      url "https://github.com/bropines/chrome-lens-py/releases/download/v4.1.0/lens_scan-macos-x86_64.zip"
      sha256 "49222249e076023a4be9b319137c85f916d621510c1cb7a104794aa86b7eb5ef"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/bropines/chrome-lens-py/releases/download/v4.1.0/lens_scan-linux-amd64.zip"
      sha256 "69fc522abc116dadf65ebb1d9a98cba96d36ed044dd130bf0c7944cc68c55d24"
    end
    on_arm do
      url "https://github.com/bropines/chrome-lens-py/releases/download/v4.1.0/lens_scan-linux-arm64.zip"
      sha256 "64127a089137a8936cc747a35bcc85e8d91fd4d1a3e2d069c16a3c505e674545"
    end
  end

  def install
    # The archive holds one folder, which Homebrew has already stepped into.
    # The whole folder has to travel together - the binary loads its extension
    # modules from beside itself - so it goes to libexec with a symlink out.
    libexec.install Dir["*"]
    bin.install_symlink libexec/"lens_scan.bin" => "lens_scan"
  end

  def caveats
    <<~EOS
      Clipboard output (--sharex) works out of the box on macOS via pbcopy.

      To translate as well as read:
        lens_scan image.png -t en

      To avoid paying startup on every call, run it as a local daemon:
        lens_scan --serve
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/lens_scan --version")
    # The machine-readable form, which outlives any rewording of the help.
    assert_match "\"version\": \"#{version}\"", shell_output("#{bin}/lens_scan version --json")
    # Routed before anything touches the network, so it works in a sandbox.
    assert_match "Commands:", shell_output("#{bin}/lens_scan --help")
    # A wrong command line is EX_USAGE (64), not a crash or a failed scan.
    shell_output("#{bin}/lens_scan --no-such-flag 2>&1", 64)
  end
end
