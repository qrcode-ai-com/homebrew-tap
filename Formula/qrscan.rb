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
      url "https://github.com/qrcode-ai-com/qrcode-barcode-scanner-rust/releases/download/v0.13.0/qrcode-barcode-scanner-cli-0.13.0-aarch64-apple-darwin.tar.gz"
      sha256 "82467e7cde4b5fdc447075e5a143f2bcb042d5450f36e220de0778b9d968610b"
    end

    on_intel do
      url "https://github.com/qrcode-ai-com/qrcode-barcode-scanner-rust/releases/download/v0.13.0/qrcode-barcode-scanner-cli-0.13.0-x86_64-apple-darwin.tar.gz"
      sha256 "0f4ec7a3a1a84d14127a2dae34d48967f24c73640cd5877de41b3ccb464dfa4e"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/qrcode-ai-com/qrcode-barcode-scanner-rust/releases/download/v0.13.0/qrcode-barcode-scanner-cli-0.13.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "3b25bb544b3f444c45720b60fd4bdd87c5652cc39e21a4383f9da6bdb602daea"
    end

    on_intel do
      url "https://github.com/qrcode-ai-com/qrcode-barcode-scanner-rust/releases/download/v0.13.0/qrcode-barcode-scanner-cli-0.13.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "97faaccc9ab0bdca5059c285538debfa41ca8bdaf92acc146efd138b35411265"
    end
  end

  resource "mixed-scan-fixture", :test do
    url "https://raw.githubusercontent.com/qrcode-ai-com/qrcode-barcode-scanner-rust/fd5df49c1a10168c867a337c5834b57b718274f0/fixtures/symbology/mixed-code128-qr.png"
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
