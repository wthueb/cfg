{
  darwinSystem,
  homeManagerModule,
  pkgs,
}:
let
  inherit (pkgs) lib;
  username = "test";
  height = 41;
  enableIntegrations = {
    yabai = true;
    skhd = true;
    amphetamine = true;
  };
  evaluate =
    homeModule:
    let
      system = darwinSystem {
        specialArgs = { inherit username; };
        modules = [
          homeManagerModule
          ./sketchybar.nix
          ./amphetamine.nix
          ../services/yabai.nix
          ../security/tcc.nix
          {
            nixpkgs.pkgs = pkgs;
            system.primaryUser = username;
            users.users.${username}.home = "/Users/${username}";

            homebrew.enable = true;
            wthueb.programs.amphetamine.enable = true;
            wthueb.services.yabai.enable = true;

            home-manager.useGlobalPkgs = true;
            home-manager.users.${username} = {
              imports = [
                ../../home/programs/sketchybar.nix
                ../../home/security/tcc.nix
                ../../home/services/skhd.nix
                ../../features/keyboard/home.nix
                homeModule
              ];
              home.stateVersion = "26.05";
              xdg.enable = true;
              wthueb.keyboard = {
                enable = true;
                yabaiBindings = true;
              };
              wthueb.programs.sketchybar = {
                enable = true;
                inherit height;
              };
            };
          }
        ];
      };
      home = system.config.home-manager.users.${username};
      yabai = system.config.wthueb.services.yabai;
      sketchybar = home.programs.sketchybar;
      options = home.wthueb.programs.sketchybar;
    in
    {
      inherit home;
      agentHeight = home.launchd.agents.sketchybar.config.EnvironmentVariables.SKETCHYBAR_HEIGHT or null;
      reservation = yabai.externalBarHeight;
      active = options.activeIntegrations;
      hasNoHooks =
        !(lib.any (enabled: enabled) (lib.attrValues options.activeIntegrations))
        && yabai.signals == ""
        && yabai.extraPackages == [ ]
        && sketchybar.extraPackages == [ ]
        && !lib.hasInfix "sketchybar --set skhd_status" home.wthueb.services.skhd.config
        && !lib.elem sketchybar.package home.wthueb.services.skhd.extraPackages;
      hasSidecar = home.xdg.configFile ? "sketchybar/bar_config.lua";
    };
  configs = {
    bash = ''
      sketchybar --bar "height=$SKETCHYBAR_HEIGHT"
    '';
    lua = ''
      local sbar = require("sketchybar")
      sbar.bar({ height = tonumber(os.getenv("SKETCHYBAR_HEIGHT")) })
    '';
  };
  custom = lib.mapAttrs (
    configType: text:
    evaluate {
      programs.sketchybar = {
        inherit configType;
        config = text;
      };
    }
  ) configs;
  unset = evaluate { };
  optedIn = evaluate { wthueb.programs.sketchybar.integrations = enableIntegrations; };
  disabled = evaluate {
    wthueb.programs.sketchybar.integrations = enableIntegrations;
    programs.sketchybar.service.enable = false;
  };
  verifyCustom =
    kind: result:
    assert result.home.programs.sketchybar.enable;
    assert result.home.programs.sketchybar.configType == kind;
    assert result.home.programs.sketchybar.config.text == configs.${kind};
    assert result.agentHeight == toString height;
    assert result.reservation == height;
    assert result.hasNoHooks && !result.hasSidecar;
    assert !lib.elem pkgs.nerd-fonts.sauce-code-pro result.home.home.packages;
    true;
  bashConfig = custom.bash.home.xdg.configFile."sketchybar/sketchybarrc".source;
  luaConfig = custom.lua.home.xdg.configFile."sketchybar/sketchybarrc".source;
in
assert lib.all (kind: verifyCustom kind custom.${kind}) (lib.attrNames custom);
assert unset.home.programs.sketchybar.config == null;
assert !(unset.home.xdg.configFile ? "sketchybar/sketchybarrc");
assert unset.agentHeight == toString height && unset.reservation == height;
assert unset.hasNoHooks && !unset.hasSidecar;
assert optedIn.active == enableIntegrations;
assert disabled.agentHeight == null && disabled.reservation == null;
assert disabled.hasNoHooks && !disabled.hasSidecar;
pkgs.runCommand "sketchybar-config-test" { } ''
  sketchybar() {
    [[ $# = 2 && $1 = --bar && $2 = height=${toString height} ]]
  }
  export -f sketchybar
  SKETCHYBAR_HEIGHT=${custom.bash.agentHeight} ${pkgs.stdenv.shell} ${bashConfig}

  SKETCHYBAR_HEIGHT=${custom.lua.agentHeight} ${lib.getExe custom.lua.home.programs.sketchybar.luaPackage} - ${luaConfig} <<'LUA'
  local appliedHeight
  package.preload.sketchybar = function()
    return { bar = function(config) appliedHeight = config.height end }
  end
  dofile(arg[1])
  assert(appliedHeight == ${toString height})
  LUA

  touch "$out"
''
