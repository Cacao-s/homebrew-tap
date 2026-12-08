cask "marknote" do
  arch arm: "aarch64", intel: "x64"

  version "0.10.0"
  sha256 arm: "43c4e2d1b242de19bd2618d7bda1b1916f356e9fc281621277168f2d4b2ea888", intel: "b2b7e9525c9c28d5d8836afe24cd57594f2b08ea20a183da32c6be9c454e3825"

  url "https://github.com/Cacao-s/marknote-official/releases/download/v#{version}/MarkNote_#{arch}.app.tar.gz"
  name "marknote"
  desc "A modern, local-first WYSIWYG Markdown editor built with Tauri, React, and CodeMirror 6."
  homepage "https://marknote.pages.dev"

  app "MarkNote.app"
end
