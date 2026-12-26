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
      url "https://github.com/qrcode-ai-com/qrcode-barcode-scanner-rust/releases/download/v0.15.0/qrcode-barcode-scanner-cli-0.15.0-aarch64-apple-darwin.tar.gz"
      sha256 "3ab422ae8dc89148dfea0bfea6811406e42972c45f2af099ee0fa92fbc077d57"
    end

    on_intel do
      url "https://github.com/qrcode-ai-com/qrcode-barcode-scanner-rust/releases/download/v0.15.0/qrcode-barcode-scanner-cli-0.15.0-x86_64-apple-darwin.tar.gz"
      sha256 "3dd38bc0bf9431bc26ec2185950a7c3d0841cc98e4b38cf077853b37228c0990"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/qrcode-ai-com/qrcode-barcode-scanner-rust/releases/download/v0.15.0/qrcode-barcode-scanner-cli-0.15.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "eb2b2fb096125c97ac1aca24c8bd7321d458388e121c6d8d23171ab2014be968"
    end

    on_intel do
      url "https://github.com/qrcode-ai-com/qrcode-barcode-scanner-rust/releases/download/v0.15.0/qrcode-barcode-scanner-cli-0.15.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "f9d4b6c0bdf707cf36b7949f1c410238a5fdf03ba9be90752a130a0bee1dc692"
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
