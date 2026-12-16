{
  darwinSystem,
  homeManagerConfiguration,
  homeManagerModule,
  pkgs,
}:
let
  inherit (pkgs) lib;
  username = "test";
  height = 41;
  standaloneHeight = 36;
  homeDirectory = "/Users/${username}";
  baseHome = {
    imports = [ ./default.nix ];
    home = {
      inherit username homeDirectory;
      stateVersion = "26.05";
    };
    xdg.enable = true;
  };
  agentHeight =
    home: home.launchd.agents.sketchybar.config.EnvironmentVariables.SKETCHYBAR_HEIGHT or null;
  standalone =
    configType: text:
    (homeManagerConfiguration {
      inherit pkgs;
      modules = [
        baseHome
        {
          wthueb.programs.sketchybar = {
            enable = true;
            height = standaloneHeight;
          };
          programs.sketchybar = {
            inherit configType;
            config = text;
          };
        }
      ];
    }).config;
  evaluate =
    {
      desktop ? true,
      dependencies ? true,
      homeModule ? { },
    }:
    let
      system = darwinSystem {
        specialArgs = { inherit username; };
        modules = [
          homeManagerModule
          ../../../features/desktop/options.nix
          ../../../features/desktop/sketchybar
          ../../../darwin/programs/amphetamine.nix
          ../../../darwin/services/yabai.nix
          ../../../darwin/security/tcc.nix
          {
            nixpkgs.pkgs = pkgs;
            system.primaryUser = username;
            users.users.${username}.home = homeDirectory;

            homebrew.enable = true;
            wthueb.desktop = {
              enable = desktop;
              barHeight = height;
            };
            wthueb.programs.amphetamine.enable = dependencies;
            wthueb.services.yabai.enable = dependencies;

            home-manager.useGlobalPkgs = true;
            home-manager.users.${username} = {
              imports = [
                baseHome
                ../../security/tcc.nix
                ../../services/skhd.nix
                ../../../features/keyboard/home.nix
                homeModule
              ];
              wthueb.keyboard = {
                enable = true;
                yabaiBindings = dependencies;
              };
            };
          }
        ];
      };
      home = system.config.home-manager.users.${username};
      yabai = system.config.wthueb.services.yabai;
      bar = home.programs.sketchybar;
    in
    {
      inherit bar;
      height = agentHeight home;
      reservation = yabai.externalBarHeight;
      menuBarHidden = home.targets.darwin.defaults.NSGlobalDomain._HIHideMenuBar;
      settings = home.xdg.configFile."sketchybar/bar_config.lua".text or null;
      inherit (yabai) signals;
      skhdHook = lib.hasInfix "sketchybar --set skhd_status" home.wthueb.services.skhd.config;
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
  custom = lib.mapAttrs standalone configs;
  verifyCustom =
    kind: home:
    assert home.programs.sketchybar.enable;
    assert home.programs.sketchybar.configType == kind;
    assert home.programs.sketchybar.config.text == configs.${kind};
    assert agentHeight home == toString standaloneHeight;
    assert !(home.xdg.configFile ? "sketchybar/bar_config.lua");
    assert !lib.elem pkgs.nerd-fonts.sauce-code-pro home.home.packages;
    true;
  bashConfig = custom.bash.xdg.configFile."sketchybar/sketchybarrc".source;
  luaConfig = custom.lua.xdg.configFile."sketchybar/sketchybarrc".source;
  bundled = evaluate { };
  userHeight = 48;
  overridden = evaluate {
    homeModule.wthueb.programs.sketchybar.height = lib.mkForce userHeight;
  };
  bare = evaluate {
    desktop = false;
    homeModule.wthueb.programs.sketchybar = {
      enable = true;
      height = standaloneHeight;
    };
  };
  disabled = evaluate { homeModule.wthueb.programs.sketchybar.enable = lib.mkForce false; };
  upstreamDisabled = evaluate { homeModule.programs.sketchybar.enable = lib.mkForce false; };
  serviceDisabled = evaluate { homeModule.programs.sketchybar.service.enable = false; };
  withoutDependencies = evaluate { dependencies = false; };
  noHooks = result: result.signals == "" && !result.skhdHook && result.bar.extraPackages == [ ];
  settingsMatch =
    enabled: result:
    result.settings != null
    && lib.all (name: lib.hasInfix "${name} = ${lib.boolToString enabled}," result.settings) [
      "yabai"
      "skhd"
      "amphetamine"
    ];
in
assert lib.all (kind: verifyCustom kind custom.${kind}) (lib.attrNames custom);
assert bundled.bar.enable && bundled.bar.configType == "lua" && bundled.bar.config.recursive;
assert bundled.height == toString height && bundled.reservation == height && bundled.menuBarHidden;
assert settingsMatch true bundled && lib.hasInfix "height = ${toString height}," bundled.settings;
assert lib.hasInfix "sketchybar --trigger window_focus" bundled.signals;
assert lib.hasInfix "sketchybar --trigger title_change" bundled.signals;
assert bundled.skhdHook && builtins.length bundled.bar.extraPackages == 1;
assert overridden.height == toString userHeight && overridden.reservation == userHeight;
assert lib.hasInfix "height = ${toString userHeight}," overridden.settings;
assert bare.bar.enable && bare.bar.config == null && bare.settings == null && noHooks bare;
assert bare.height == toString standaloneHeight && bare.reservation == standaloneHeight;
assert lib.all
  (
    result:
    !result.bar.enable
    && result.bar.config == null
    && result.settings == null
    && result.height == null
    && result.reservation == null
    && !result.menuBarHidden
    && noHooks result
  )
  [
    disabled
    upstreamDisabled
  ];
assert serviceDisabled.bar.enable && serviceDisabled.bar.config != null;
assert
  serviceDisabled.height == null
  && serviceDisabled.reservation == null
  && !serviceDisabled.menuBarHidden;
assert settingsMatch false serviceDisabled && noHooks serviceDisabled;
assert withoutDependencies.height == toString height && withoutDependencies.reservation == null;
assert settingsMatch false withoutDependencies && noHooks withoutDependencies;
pkgs.runCommand "sketchybar-config-test" { } ''
  sketchybar() {
    [[ $# = 2 && $1 = --bar && $2 = height=${toString standaloneHeight} ]]
  }
  export -f sketchybar
  SKETCHYBAR_HEIGHT=${agentHeight custom.bash} ${pkgs.stdenv.shell} ${bashConfig}

  SKETCHYBAR_HEIGHT=${agentHeight custom.lua} ${lib.getExe custom.lua.programs.sketchybar.luaPackage} - ${luaConfig} <<'LUA'
  local appliedHeight
  package.preload.sketchybar = function()
    return { bar = function(config) appliedHeight = config.height end }
  end
  dofile(arg[1])
  assert(appliedHeight == ${toString standaloneHeight})
  LUA

  touch "$out"
''
