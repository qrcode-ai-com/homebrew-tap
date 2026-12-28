class Qrscan < Formula
  desc "Read QR codes and barcodes from local images"
  homepage "https://qrcode-ai.com/en-US/qr-code-scanner/cli"
  license all_of: ["MIT", "Apache-2.0", "ISC"]

  livecheck do
    url :stable
    strategy :github_latest
  end

  on_macos do
    on_arm do
      url "https://github.com/qrcode-ai-com/qrcode-barcode-scanner-rust/releases/download/v0.16.0/qrcode-barcode-scanner-cli-0.16.0-aarch64-apple-darwin.tar.gz"
      sha256 "f5def1f09390205526b7bfeaa293b1a09617ae40a2d81102c2a7e11d8c465a92"
    end

    on_intel do
      url "https://github.com/qrcode-ai-com/qrcode-barcode-scanner-rust/releases/download/v0.16.0/qrcode-barcode-scanner-cli-0.16.0-x86_64-apple-darwin.tar.gz"
      sha256 "d646491dba7425cdb21a6a8372207edb0ff06744a6a6b5efec663cea09d075df"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/qrcode-ai-com/qrcode-barcode-scanner-rust/releases/download/v0.16.0/qrcode-barcode-scanner-cli-0.16.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "e3628db2a986eb91b46fcf2319c0c7cd6103287331cb96453f5e022cc73aa9c4"
    end

    on_intel do
      url "https://github.com/qrcode-ai-com/qrcode-barcode-scanner-rust/releases/download/v0.16.0/qrcode-barcode-scanner-cli-0.16.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "59a69409d173e1e56add1adf4bf9979e906c8884ae4825a88b6239c3c0da0025"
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
