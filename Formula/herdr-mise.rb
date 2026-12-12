require "net/http"

class HerdrMise < Formula
  desc "Localhost kitchen visualizer for Herdr coding agents"
  homepage "https://github.com/funsaized/herdr-mise"
  license "MIT"
  depends_on "herdr"

  if OS.mac? && Hardware::CPU.arm?
    url "https://github.com/funsaized/herdr-mise/releases/download/v0.8.0/herdr-mise-v0.8.0-aarch64-apple-darwin.tar.gz"
    sha256 "6f0b9985c7efdafa4207fa914642dbfe1d1b96e1bff410be7227a0a61cb21ae1"
  elsif OS.mac?
    url "https://github.com/funsaized/herdr-mise/releases/download/v0.8.0/herdr-mise-v0.8.0-x86_64-apple-darwin.tar.gz"
    sha256 "7fe37a778e9d9c6d96c8a5aa4e2892664c00c4e109fd2d60ea62d57819df77a1"
  else
    url "https://github.com/funsaized/herdr-mise/releases/download/v0.8.0/herdr-mise-v0.8.0-x86_64-unknown-linux-gnu.tar.gz"
    sha256 "9e3e32ba956400de0c1263c0a190ec0c822a4a42d0ed174ae31780004039af61"
  end

  on_linux do
    depends_on arch: :x86_64
  end

  def install
    bin.install "herdr-mise"
    prefix.install "LICENSE", "THIRD_PARTY_NOTICES.txt"
  end

  test do
    port = free_port
    environment = {
      "HOME"              => testpath.to_s,
      "XDG_CONFIG_HOME"   => (testpath/"config").to_s,
      "XDG_DATA_HOME"     => (testpath/"data").to_s,
      "HERDR_MISE_PORT"   => port.to_s,
      "HERDR_SOCKET_PATH" => (testpath/"missing.sock").to_s,
    }
    pid = spawn environment, bin/"herdr-mise"

    begin
      response = nil
      30.times do
        response = Net::HTTP.get_response(URI("http://127.0.0.1:#{port}/"))
        break if response.is_a?(Net::HTTPSuccess)
      rescue Errno::ECONNREFUSED
        sleep 0.2
      end
      assert_match(%r{assets/index-[^"']+\.js}, response&.body)
    ensure
      Process.kill("TERM", pid)
      Process.wait(pid)
    end
  end
end
