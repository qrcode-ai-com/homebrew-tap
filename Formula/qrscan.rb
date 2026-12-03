class Qrscan < Formula
  desc "Read QR codes and barcodes from local images"
  homepage "https://qrcode-ai.com/"
  version "0.12.3"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/qrcode-ai-com/qrcode-barcode-scanner-rust/releases/download/v0.12.3/qrcode-barcode-scanner-cli-0.12.3-aarch64-apple-darwin.tar.gz"
      sha256 "107c45facc2aae95c745076a88e09f5ad3ad6eef1d6cbff7de8e0e93495cd361"
    end

    on_intel do
      url "https://github.com/qrcode-ai-com/qrcode-barcode-scanner-rust/releases/download/v0.12.3/qrcode-barcode-scanner-cli-0.12.3-x86_64-apple-darwin.tar.gz"
      sha256 "9677ce490b534cf301a256c5b57bb9868ea708463ce3c052197162b9d14162df"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/qrcode-ai-com/qrcode-barcode-scanner-rust/releases/download/v0.12.3/qrcode-barcode-scanner-cli-0.12.3-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "34b395dcd8a845acec2808a5b5734d8f7fa9004cea1e3b1a213c5e0a52c33998"
    end

    on_intel do
      url "https://github.com/qrcode-ai-com/qrcode-barcode-scanner-rust/releases/download/v0.12.3/qrcode-barcode-scanner-cli-0.12.3-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "c4d8126e84bb295b895f14b9050de6a1a670a6623cc1bd8fd62199647a7c9a03"
    end
  end

  resource "mixed-scan-fixture" do
    url "https://raw.githubusercontent.com/qrcode-ai-com/qrcode-barcode-scanner-rust/0fe9f1c52ace92fc9eee086ee62adbae98a4abd3/fixtures/symbology/mixed-code128-qr.png"
    sha256 "c636e8d56df483ff1ec06dbe9b5bcba226c579f8fc1c3d10c4ccf4e100762ec8"
  end

  def install
    bin.install "qrscan"
    pkgshare.install "LICENSE", "LICENSE-APACHE-2.0", "LICENSING.md", "THIRD-PARTY.md",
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
