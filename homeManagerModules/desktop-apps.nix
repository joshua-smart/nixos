{
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ./alacritty.nix
    ./firefox.nix
  ];

  xdg = {
    portal.enable = true;
    mime.enable = true;
    mimeApps = {
      enable = true;
      defaultApplications = {
        "video/mp4" = [
          "vlc.desktop"
        ];
      }
      // (lib.listToAttrs (
        map
          (t: {
            name = t;
            value = "firefox.desktop";
          })
          [
            "application/pdf"
            "image/png"
            "image/jpeg"
          ]
      ));
      defaultApplicationPackages = with pkgs; [ vlc ];
    };
  };
  xdg.configFile."mimeapps.list".force = true;

  programs.vscodium.enable = true;

  home.packages = with pkgs; [
    thunderbird
    discord
    obsidian
    spotify
  ];
}
