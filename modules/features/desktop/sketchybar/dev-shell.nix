{ pkgs }:
let
  inherit (pkgs) lib sbarlua sketchybar;
  lua = sbarlua.passthru.luaModule;
  libs = [
    sbarlua
    lua.pkgs.inspect
  ];
  preview = pkgs.writeShellApplication {
    name = "sketchybar-preview";
    runtimeInputs = [ sketchybar ];
    text = builtins.readFile ./preview.sh;
  };
in
pkgs.mkShellNoCC {
  packages = [
    lua
    sketchybar
    pkgs.yabai
    preview
  ]
  ++ libs;
  env = {
    LUA_PATH = lib.concatMapStringsSep ";" lua.pkgs.getLuaPath libs + ";;";
    LUA_CPATH = lib.concatMapStringsSep ";" lua.pkgs.getLuaCPath libs + ";;";
  };
}
