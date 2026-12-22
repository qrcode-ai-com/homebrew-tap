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
      url "https://github.com/qrcode-ai-com/qrcode-barcode-scanner-rust/releases/download/v0.14.1/qrcode-barcode-scanner-cli-0.14.1-aarch64-apple-darwin.tar.gz"
      sha256 "ec703aaa640e5ed0c20f9d7e5ae6c838dd19ab2ca3a451d2bc3094e2a5b7f38c"
    end

    on_intel do
      url "https://github.com/qrcode-ai-com/qrcode-barcode-scanner-rust/releases/download/v0.14.1/qrcode-barcode-scanner-cli-0.14.1-x86_64-apple-darwin.tar.gz"
      sha256 "3d3737b6c60e5dfecda1cce8d70086024f7f2468f61388150d54aadc4f21bca9"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/qrcode-ai-com/qrcode-barcode-scanner-rust/releases/download/v0.14.1/qrcode-barcode-scanner-cli-0.14.1-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "eef1c4304606d514175b78db99c20181ca45a90af8eb480956e52cf50f3b52d4"
    end

    on_intel do
      url "https://github.com/qrcode-ai-com/qrcode-barcode-scanner-rust/releases/download/v0.14.1/qrcode-barcode-scanner-cli-0.14.1-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "d462930655c196faaa218048f84ede3a805adab49bc434e77b199f50d775e875"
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
