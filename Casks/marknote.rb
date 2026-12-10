cask "marknote" do
  version "0.10.0"
  sha256 "43c4e2d1b242de19bd2618d7bda1b1916f356e9fc281621277168f2d4b2ea888"

  url "https://github.com/Cacao-s/marknote-official/releases/download/v#{version}/MarkNote_aarch64.app.tar.gz"
  name "marknote"
  desc "A modern, local-first WYSIWYG Markdown editor built with Tauri, React, and CodeMirror 6."
  homepage "https://marknote.pages.dev"

  depends_on arch: :arm64

  app "MarkNote.app"
end
