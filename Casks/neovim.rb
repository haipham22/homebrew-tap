cask "neovim" do
  arch arm: "-arm64", intel: "-x86_64"

  version "0.13.0"
  sha256 arm:          "e7370c530d093f0e3091fb49a0251f541bfa2dcadc09f39acc78521e0f011c47",
         intel:        "3762e9267659514fd361f3bed754be47ac28b416c4fa83098c88ff2a286eee79",
         x86_64_linux: "c5729f72f4e1928b5a986237f6b9e0751471724734389c3d6110dab857a805a0"

  # Match this tap's Linux support; upstream also publishes Linux ARM64.
  on_linux do
    depends_on arch: :x86_64
  end

  name "Neovim"
  desc "Vim-fork focused on extensibility and agility"
  homepage "https://neovim.io/"

  if OS.mac?
    depends_on :macos
    url "https://github.com/neovim/neovim/releases/download/v#{version}/nvim-macos#{arch}.tar.gz"
    binary "nvim-macos#{arch}/bin/nvim"
    manpage "nvim-macos#{arch}/share/man/man1/nvim.1"
  else
    os linux: "linux"
    url "https://github.com/neovim/neovim/releases/download/v#{version}/nvim-linux-x86_64.tar.gz"
    binary "nvim-linux-x86_64/bin/nvim"
    manpage "nvim-linux-x86_64/share/man/man1/nvim.1"
  end

  livecheck do
    url "https://github.com/neovim/neovim/releases/latest"
    strategy :github_latest
  end

  zap trash: [
    "~/.cache/nvim",
    "~/.config/nvim",
    "~/.local/share/nvim",
  ]
end
