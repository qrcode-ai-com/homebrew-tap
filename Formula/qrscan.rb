class Qrscan < Formula
  desc "Read QR codes and barcodes from local images"
  homepage "https://qrcode-ai.com/en-US/qr-code-scanner/cli"
  license all_of: ["MIT", "Apache-2.0"]

  livecheck do
    url :stable
    strategy :github_latest
  end

  on_macos do
    on_arm do
      url "https://github.com/qrcode-ai-com/qrcode-barcode-scanner-rust/releases/download/v0.14.2/qrcode-barcode-scanner-cli-0.14.2-aarch64-apple-darwin.tar.gz"
      sha256 "ba5b70289e817dc534920c8f3bb76752457c9a223f6314976e461139883e6c16"
    end

    on_intel do
      url "https://github.com/qrcode-ai-com/qrcode-barcode-scanner-rust/releases/download/v0.14.2/qrcode-barcode-scanner-cli-0.14.2-x86_64-apple-darwin.tar.gz"
      sha256 "c81c0d2917271ee93faf1b386b326929782cc3537c26ce8fa3a73dfa9b3aa007"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/qrcode-ai-com/qrcode-barcode-scanner-rust/releases/download/v0.14.2/qrcode-barcode-scanner-cli-0.14.2-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "9a8b93732e1ec3f401e4db0ff61c61b7146e8d80d2c46eeafd524372f7673fd7"
    end

    on_intel do
      url "https://github.com/qrcode-ai-com/qrcode-barcode-scanner-rust/releases/download/v0.14.2/qrcode-barcode-scanner-cli-0.14.2-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "e05d791f4671bc94793cb7549f4b985d2baede57fd6adcb6e2c6141212de6dc6"
    end
  end

  resource "mixed-scan-fixture", :test do
    url "https://raw.githubusercontent.com/qrcode-ai-com/qrcode-barcode-scanner-rust/9c880467ba37e8e412cfe37b1b14d7f9f5bf4d6a/fixtures/symbology/mixed-code128-qr.png"
    sha256 "c636e8d56df483ff1ec06dbe9b5bcba226c579f8fc1c3d10c4ccf4e100762ec8"
  end

  def install
    bin.install "qrscan"
    pkgshare.install "LICENSE", "LICENSE-APACHE-2.0", "LICENSING.md", "NOTICE", "THIRD-PARTY.md",
                     "THIRD-PARTY-LICENSES.txt", "COPYRIGHT-rust-std.html", "SOURCE.md", "build-info.json"
  end

  test do
    require "json"

    assert_equal "qrscan #{version}\n", shell_output("#{bin}/qrscan --version")

    resource("mixed-scan-fixture").stage do
      %w[fast frame full].each do |profile|
        report = JSON.parse(shell_output("#{bin}/qrscan mixed-code128-qr.png --profile #{profile} --budget-ms 0"))
        expected = [["code128", "STOCK-4827"], ["qr_code", "https://qrc-ai.com/76xMa"]]
        decoded = report.fetch("detections").map { |item| [item.fetch("symbology"), item.dig("content", "text")] }
        assert_equal expected, decoded.sort, profile
      end
    end
  end
end
