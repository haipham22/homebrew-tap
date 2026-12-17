cask "saint" do
  arch arm: "_aarch64", intel: "_x64"

  version "1.5.12"
  sha256 arm:          "089b6efe7eaad30b344b8238a9d5e9a3adb7d2570e0355a710dd6485cb7a83d9",
         intel:        "fbcace5c1ef1c679140e63b156576bbdf1ec06e1bcb4f7fe5af19b9624945072",
         x86_64_linux: "e5cacd8835420d0d4324a1ab44c3c260db5d8a3191354a4d4276932f15f50a54"

  # No linux-arm build upstream; declare it so brew bump stops probing that arch.
  on_linux do
    depends_on arch: :x86_64
  end

  if OS.mac?
    depends_on macos: :ventura
    url "https://github.com/Locotine/saint-hyper-agent/releases/download/v#{version}/Saint-Hyper-Agent_#{version}#{arch}.dmg"
    app "Saint Hyper Agent.app"
    zap trash: [
      "~/Library/Application Support/Saint",
      "~/Library/Caches/Saint",
      "~/Library/Preferences/com.locotine.saint.plist",
      "~/Library/Saved Application State/com.locotine.saint.savedState",
    ]
  else
    os linux: "linux"
    url "https://github.com/Locotine/saint-hyper-agent/releases/download/v#{version}/Saint-Hyper-Agent_#{version}_amd64.AppImage"
    binary "saint"
    artifact "saint.png",
             target: "#{Dir.home}/.local/share/icons/hicolor/1024x1024/apps/saint.png"
    artifact "saint.desktop",
             target: "#{Dir.home}/.local/share/applications/saint.desktop"

    preflight_steps do
      write_file "{{staged_path}}/saint-setup.sh", <<~'SH'
        #!/bin/sh
        set -e
        stage="{{staged_path}}"
        appimage_name="$(find "$stage" -maxdepth 1 -type f -name 'Saint-*.AppImage' -printf '%f\n' | sort -V | tail -n1)"
        [ -n "$appimage_name" ] || exit 1
        appimage="$stage/$appimage_name"
        chmod 0755 "$appimage"
        # Wrapper: extract-and-run avoids the libfuse2 + fusermount dependency
        # (unprivileged userns is blocked on Ubuntu 24.04, so FUSE mounts fail).
        # \$@ is escaped so the inner wrapper keeps its own "$@".
        cat > "{{staged_path}}/saint" <<EOF
        #!/bin/sh
        exec "$appimage" --appimage-extract-and-run --no-sandbox --class=saint --ozone-platform=x11 "\$@"
        EOF
        chmod 0755 "{{staged_path}}/saint"

        # Extract only the icon from the AppImage; unsquashfs is optional, the
        # menu entry falls back to a generic icon without it. The last "hsqs"
        # magic wins: the ELF runtime contains a stray one before the real
        # squashfs superblock. Icons sit at the squashfs root since the
        # Saint-Hyper-Agent rename, so glob for them instead of hardcoding.
        if command -v unsquashfs >/dev/null 2>&1; then
          offset="$(grep -abo hsqs "$appimage" | tail -n1 | cut -d: -f1)"
          if unsquashfs -o "$offset" -f -d "{{staged_path}}/icon" "$appimage" \
               "*.png" >/dev/null 2>&1; then
            icon="$(find "{{staged_path}}/icon" -maxdepth 2 -type f -name "*.png" \
                     | sort | tail -n1)"
            [ -n "$icon" ] && cp "$icon" "{{staged_path}}/saint.png"
            rm -rf "{{staged_path}}/icon"
          fi
        fi

        mkdir -p "$HOME/.local/share/applications"
        mkdir -p "$HOME/.local/share/icons/hicolor/1024x1024/apps"
        # Icon=saint resolves via the hicolor theme: the artifact stanza below
        # installs saint.png into ~/.local/share/icons/hicolor/1024x1024/apps.
        # ($HOME inside the brew sandbox is a redirected path, unusable here.)
        cat > "{{staged_path}}/saint.desktop" <<EOF
        [Desktop Entry]
        Name=Saint
        Comment=Saint desktop build
        Exec={{HOMEBREW_PREFIX}}/bin/saint %U
        Icon=saint
        Type=Application
        StartupNotify=true
        StartupWMClass=saint
        Categories=Development;
        MimeType=x-scheme-handler/saint;
        Keywords=saint;agent;ai;
        EOF
      SH
      run "/bin/sh", args: ["{{staged_path}}/saint-setup.sh"], writable_paths: ["{{staged_path}}"]
    end

    zap trash: [
      "~/.config/Saint",
      "~/.saint",
    ]
  end

  name "Saint"
  desc "Focused workspace for coding agents"
  homepage "https://github.com/Locotine/saint-hyper-agent"

  livecheck do
    url "https://github.com/Locotine/saint-hyper-agent/releases/latest"
    strategy :github_latest
  end

  auto_updates true
end
