{ pkgs, ... }:

{
  # SSH client configuration
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;

    # Load keys into the running agent on first use so no manual `ssh-add` is
    # needed after a restart.
    settings."*".AddKeysToAgent = "yes";
  };

  # Terminfo source files for terminal emulators
  home.file = {
    ".terminfo/xterm-ghostty.terminfo".source = ../../../config/terminfo/xterm-ghostty.terminfo;
    ".terminfo/wezterm.terminfo".source = ../../../config/terminfo/wezterm.terminfo;
  };

  # Compile terminfo on activation so TERM works when SSH'ing in
  home.activation.compileTerminfo = ''
    ${pkgs.ncurses}/bin/tic -x -o ~/.terminfo ~/.terminfo/xterm-ghostty.terminfo
    ${pkgs.ncurses}/bin/tic -x -o ~/.terminfo ~/.terminfo/wezterm.terminfo
  '';
}
