{ config, lib, ... }:
{
  homebrew = {
    brews = [ "glab" "tailscale" ];
    casks = [ "chatgpt" "discord" "minecraft" "obs" "steam" "tailscale-app" ];
  };

  home-manager.users.${config.system.primaryUser}.programs.zsh.initContent = lib.mkOrder 780 ''
    # Populate Homebrew's completion directories before Oh My Zsh initializes.
    eval "$(/opt/homebrew/bin/brew shellenv)"
  '';
}
