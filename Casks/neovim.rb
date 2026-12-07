cask "neovim" do
  arch arm: "-arm64", intel: "-x86_64"

  version "0.12.7"
  sha256 arm:          "465d836c7a5bf950f026c4f2debc4764f5699a26e56f431da098bcbbfeab2c70",
         intel:        "1a50e1483158dd5a12e7ebdbdef194848950e25589e948ddfa00ec02fd49c7b5",
         x86_64_linux: "bb488a65a18b75c4bf35f128ac91b962eab845ba0e89685f33609b70f6090a12"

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
