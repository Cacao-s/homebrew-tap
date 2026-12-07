cask "marknote" do
  arch arm: "aarch64", intel: "x64"

  version "0.10.0"
  sha256 arm: "bc38908e5f0459ad76d7f5ca998bdde9b1411db053fee9613ffe97f0c224ce88", intel: "ca32050085d65d8eb59961af05901f5f5fd25422923852018d4cc7391914a8f4"

  url "https://github.com/Cacao-s/marknote-official/releases/download/v#{version}/MarkNote_#{version}_#{arch}.dmg"
  name "marknote"
  desc "A modern, local-first WYSIWYG Markdown editor built with Tauri, React, and CodeMirror 6."
  homepage "https://marknote.pages.dev"

  app "MarkNote.app"
end
