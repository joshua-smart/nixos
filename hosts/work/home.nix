{
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ../../homeManagerModules/shell.nix
    ../../homeManagerModules/alacritty.nix
  ];
  programs.git.settings = {
    user = {
      email = lib.mkForce "joshua.smart@atos.net";
      signingkey = "244FACEB2563A3AC";
    };
    commit.gpgsign = true;
  };

  home.stateVersion = "26.05";

  programs.home-manager.enable = true;
  home.username = "js";
  home.homeDirectory = "/Users/js";

  programs.alacritty.settings.window.opacity = lib.mkForce 1;
  programs.alacritty.settings.font.normal.family = lib.mkForce "FiraCode Nerd Font";
  programs.alacritty.settings.font.size = lib.mkForce 13;
  programs.alacritty.settings.window.option_as_alt = lib.mkForce "OnlyLeft";

  programs.ssh.settings.github = {
    host = "github.com";
    hostname = "ssh.github.com";
    port = 443;
    user = "git";
  };

  programs.vscodium.enable = true;
  programs.claude-code = {
    enable = true;
    # Written to ~/.claude/CLAUDE.md (global instructions for every session).
    context = ./CLAUDE.md;
    # rtk rewrites Bash commands (git, ls, grep, ...) to token-saving equivalents.
    settings.hooks.PreToolUse = [
      {
        matcher = "Bash";
        hooks = [
          {
            type = "command";
            command = "${pkgs.rtk}/bin/rtk hook claude";
          }
        ];
      }
    ];
  };
  # The nixpkgs claude-code wrapper defaults to CLAUDE_CODE_CERT_STORE=system,
  # which fails TLS verification on macOS; include the bundled roots too.
  home.sessionVariables.CLAUDE_CODE_CERT_STORE = "bundled,system";

  home.packages = with pkgs; [
    minizinc-ide
    or-tools
    pgmodeler
    obsidian
    jetbrains.idea
    spotify
    github-copilot-cli
    rectangle
    opencode
    myPackages.claude-desktop
  ];
}
