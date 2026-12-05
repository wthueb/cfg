{
  lib,
  prefix ? "",
  exclude ? [ ],
}:
let
  root = ../dotfiles;
  files =
    dir:
    lib.concatLists (
      lib.mapAttrsToList (
        name: type:
        let
          path = if dir == "" then name else "${dir}/${name}";
        in
        if builtins.elem path exclude then
          [ ]
        else if type == "regular" then
          [ path ]
        else
          files path
      ) (builtins.readDir "${root}/${dir}")
    );
in
lib.genAttrs (files prefix) (path: {
  source = "${root}/${path}";
})
