class Pepper < Formula
  desc "MCP server for iOS Simulator apps — runtime control via dylib injection"
  homepage "https://github.com/skwallace36/Pepper"
  url "https://github.com/skwallace36/Pepper/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "REPLACE_WITH_SHA256_ON_FIRST_RELEASE"
  license "MIT"
  version "0.1.0"

  # Until a stable release is tagged, install from HEAD:
  #   brew install --HEAD skwallace36/pepper/pepper
  head "https://github.com/skwallace36/Pepper.git", branch: "main"

  depends_on "python@3.12"

  # Python dependencies. Regenerate with:
  #   brew update-python-resources Formula/pepper.rb
  resource "mcp" do
    url "https://files.pythonhosted.org/packages/source/m/mcp/mcp-1.26.0.tar.gz"
    sha256 "db6e2ef491eecc1a0d93711a76f28dec2e05999f93afd48795da1c1137142c66"
  end

  resource "websockets" do
    url "https://files.pythonhosted.org/packages/source/w/websockets/websockets-16.0.tar.gz"
    sha256 "5f6261a5e56e8d5c42a4497b364ea24d94d9563e8fbd44e78ac40879c60179b5"
  end

  def install
    venv = libexec/"venv"

    # Create virtualenv with bundled Python
    system Formula["python@3.12"].opt_bin/"python3", "-m", "venv", venv

    # Install mcp and websockets (and their transitive deps) from resources
    resources.each do |r|
      r.stage { system venv/"bin/pip", "install", "--no-deps", "." }
    end

    # Install transitive deps from PyPI (allowed in taps; see README)
    system venv/"bin/pip", "install", "--quiet",
           "anyio", "httpx", "httpx-sse", "jsonschema",
           "pydantic", "pydantic-settings", "python-multipart",
           "sse-starlette", "starlette", "typing-extensions",
           "typing-inspection", "uvicorn"

    # Install tool scripts into libexec so they share the same directory
    libexec.install Dir["tools/*"]

    # Wrapper: set PYTHONPATH so scripts find their sibling modules
    %w[pepper-ctl pepper-mcp].each do |cmd|
      (bin/cmd).write <<~SHELL
        #!/bin/bash
        PYTHONPATH="#{libexec}" exec "#{venv}/bin/python3" "#{libexec}/#{cmd}" "$@"
      SHELL
      (bin/cmd).chmod 0755
    end
  end

  def caveats
    <<~EOS
      Pepper tools are installed. To use the MCP server:

        claude mcp add pepper -- #{bin}/pepper-mcp

      The dylib (injected into iOS Simulator apps) is not built by Homebrew.
      Build it from the cloned source with:

        make build

      Xcode must be installed (not just Command Line Tools).
    EOS
  end

  test do
    assert_match "pepper-ctl", shell_output("#{bin}/pepper-ctl help 2>&1")
  end
end
