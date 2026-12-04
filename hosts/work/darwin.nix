{ pkgs, ... }: {
  environment.systemPackages = [
    pkgs.helix
    pkgs.nh
    pkgs.docker
  ];

  environment.variables = {
    NH_FLAKE = "/Users/js/Projects/nixos";
  };

  nix.settings.experimental-features = "nix-command flakes";
  system.stateVersion = 6;
  nixpkgs.hostPlatform = "aarch64-darwin";

  programs.zsh.enable = true;

  users = {
    knownUsers = [ "js" ];
    users.js = {
      shell = pkgs.zsh;
      uid = 501;
    };
  };
  system.primaryUser = "js";

  security.pam.services.sudo_local.touchIdAuth = true;

  fonts.packages = with pkgs; [
    nerd-fonts.fira-code
  ];

  services.tailscale.enable = true;
}
