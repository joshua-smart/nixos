{ lib, pkgs, ... }: {
  programs.alacritty =
    let
      inherit (lib) recursiveUpdate;
      theme =
        name:
        fromTOML (
          builtins.readFile (
            pkgs.fetchFromGitHub {
              owner = "alacritty";
              repo = "alacritty-theme";
              rev = "a4041ae";
              sha256 = "sha256-A5Xlu6kqB04pbBWMi2eL+pp6dYi4MzgZdNVKztkJhcg=";
            }
            + "/themes/${name}.toml"
          )
        );
    in
    {
      enable = true;
      settings = {
        font.size = 12;
        font.normal = {
          family = "FiraCodeNerdFontPropo";
          style = "Regular";
        };
        window = {
          padding = {
            x = 4;
            y = 4;
          };
          opacity = 0.6;
          title = "Terminal";
        };
        env.TERM = "xterm-256color";
      }
      // recursiveUpdate (theme "doom_one") { colors.primary.foreground = "#eeeeee"; };
    };
}
