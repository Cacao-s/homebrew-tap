cask "marknote" do
  arch arm: "aarch64", intel: "x64"

  version "0.9.1"
  sha256 arm: "b438c444c3abd093d42113120fe4fa4277fbfc26b9531ba8ad9c6e3a789a2d5c", intel: "3e71f60a0febf24fd5b7d56ff587f726ada6cb7658483924dfeeee15000a9e5d"

  url "https://github.com/Cacao-s/marknote-official/releases/download/v#{version}/MarkNote_#{version}_#{arch}.dmg"
  name "marknote"
  desc "A modern, local-first WYSIWYG Markdown editor built with Tauri, React, and CodeMirror 6."
  homepage "https://marknote.pages.dev"

  app "MarkNote.app"
end
