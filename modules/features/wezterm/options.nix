{ lib, ... }:
{
  options.wthueb.programs.wezterm.muxServer.enable = lib.mkEnableOption ''
    the managed WezTerm mux server for the primary user (requires the WezTerm app on macOS)
  '';
}
