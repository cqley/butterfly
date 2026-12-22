{
  description = "butterfly, desktop shell";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      each = f: nixpkgs.lib.genAttrs systems (s: f nixpkgs.legacyPackages.${s});

      package =
        { lib, stdenvNoCC, makeWrapper, writeText, live ? false, quickshell, networkmanager, ddcutil
        , brightnessctl, grim, wl-clipboard, gpu-screen-recorder, wf-recorder, wl-screenrec
        , imagemagick, gawk, awww, cava, inter, courier-prime, nerd-fonts }:
        let
          deps = [
            networkmanager ddcutil brightnessctl grim wl-clipboard gpu-screen-recorder
            wf-recorder wl-screenrec imagemagick gawk awww cava
          ];
          fonts = writeText "butterfly-fonts.conf" ''
            <?xml version="1.0"?>
            <!DOCTYPE fontconfig SYSTEM "fonts.dtd">
            <fontconfig>
              <include ignore_missing="yes">/etc/fonts/fonts.conf</include>
              <dir>${inter}/share/fonts</dir>
              <dir>${courier-prime}/share/fonts</dir>
            </fontconfig>
          '';
        in
        stdenvNoCC.mkDerivation {
          pname = "butterfly";
          version = "0-unstable";
          src = ./quickshell;
          nativeBuildInputs = [ makeWrapper ];
          installPhase = ''
            runHook preInstall
            mkdir -p $out/share/butterfly
            cp -r . $out/share/butterfly
            makeWrapper ${lib.getExe quickshell} $out/bin/butterfly \
              ${lib.optionalString (!live) "--set-default QS_CONFIG_PATH $out/share/butterfly"} \
              --set-default FONTCONFIG_FILE ${fonts} \
              --suffix PATH : ${lib.makeBinPath deps}
            runHook postInstall
          '';
          meta = {
            description = "desktop shell";
            homepage = "https://github.com/cqley/butterfly";
            mainProgram = "butterfly";
            platforms = lib.platforms.linux;
          };
        };

      options = { lib, pkgs }: {
        enable = lib.mkEnableOption "butterfly";
        live = lib.mkEnableOption "running from ~/.config/quickshell instead of the pinned copy";
        package = lib.mkOption {
          type = lib.types.package;
          default = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
          description = "the butterfly package";
        };
      };

      pick = cfg: if cfg.live then cfg.package.override { live = true; } else cfg.package;
    in
    {
      packages = each (pkgs: rec {
        butterfly = pkgs.callPackage package { };
        live = butterfly.override { live = true; };
        default = butterfly;
      });

      nixosModules.default = { config, lib, pkgs, ... }:
        let cfg = config.programs.butterfly; in
        {
          options.programs.butterfly = options { inherit lib pkgs; };
          config = lib.mkIf cfg.enable {
            environment.systemPackages = [ (pick cfg) pkgs.adw-gtk3 pkgs.qt6Packages.qt6ct ];
            fonts.packages = [ pkgs.inter pkgs.courier-prime ];
            services.upower.enable = lib.mkDefault true;
          };
        };

      homeManagerModules.default = { config, lib, pkgs, ... }:
        let cfg = config.programs.butterfly; in
        {
          options.programs.butterfly = options { inherit lib pkgs; };
          config = lib.mkIf cfg.enable {
            home.packages = [ (pick cfg) pkgs.inter pkgs.courier-prime pkgs.adw-gtk3 pkgs.qt6Packages.qt6ct ];
            fonts.fontconfig.enable = true;
          };
        };
    };
}
