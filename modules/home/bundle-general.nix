{ config, lib, pkgs, inputs, ... }:

let
  cfg = config.bundles.general;
in
{
  imports = [
    ./program-git.nix
    ./program-kitty.nix
    ./program-vim.nix
    ./program-neovim.nix
    ./program-btop.nix
    ./program-claude-code.nix
    ./desktop-default-apps.nix
  ];
  options.bundles.general = {
    enable = lib.mkEnableOption "General always-installed user packages bundle";
  };

  config = lib.mkIf cfg.enable {
    services.udiskie.enable = true;
    programs.git.enable = true;
    programs.kitty.enable = true;
    programs.vim.enable = true;
    programs.neovim.enable = true;
    programs.btop.enable = true;
    programs.claude-code.enable = true;

    home.packages = with pkgs; [
      inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
      firefox
      thunderbird
      obsidian
      whatsapp-electron
      telegram-desktop

      # Common daily drivers (adjust to taste)
      mpv
      vlc
      feh
      kdePackages.gwenview
      kdePackages.okular
      mc

      # Archives / utilities
      unzip
      zip
      p7zip
      ripgrep
      fd
      jq
      tree
      fzf
      qdirstat
      kdePackages.ark
      gnome-disk-utility

      # Webcam controls (V4L2: focus, exposure, white balance, ...)
      cameractrls-gtk4

      # AppImage management
      gearlever

      # Bootable USB drive creator
      impression

      ffmpeg
      lazygit

      python315
      wev
      powertop
    ];
  };
}
