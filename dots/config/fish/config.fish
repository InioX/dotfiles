starship init fish | source

# function fish_greeting
#     fastfetch
# end

set fish_greeting

direnv hook fish | source

if status is-interactive
    alias lst="eza --icons=auto -T --short-nix"
    alias ls="eza --icons=auto --short-nix"
    alias cd="z"
    alias nvide="neovide"
    alias flake-update="nix flake update --flake ~/dev/dotfiles/nixos"
    alias nix-update="nh os switch ~/dev/dotfiles/nixos"
    alias develop="nix develop -c fish"
    alias reboot-windows="systemctl reboot --boot-loader-entry=auto-windows"
    alias nix-update-server="nh os switch ~/dev/dotfiles/nixos#server --target-host ini@server"

    function nix-run
        nix run -- "nixpkgs#$argv[1]" $argv[2..-1]
    end

    function start-live-server
        live-server --port 5500 -o $argv
    end

    function fix-jellyfin-tv
      if test (count $argv) -lt 1
          echo "Usage: fix-jellyfin-tv <filename>"
          return 1
      end

      set -l src $argv[1]
      set -l base (string replace -r '\.[^.]*$' '' -- $src)
      set -l tmp "$base.tvfix.mkv"
      set -l out "$base.mkv"

      ffmpeg -i "$src" -c:v libx264 -crf 21 -preset veryfast -profile:v high -level:v 4.1 -pix_fmt yuv420p -c:a copy "$tmp"
      or begin
          rm -f "$tmp"
          echo "FFmpeg failed; kept original file."
          return 1
      end

      rm -f -- "$src"
      mv -f -- "$tmp" "$out"
      echo "Replaced with $out"
end

end
