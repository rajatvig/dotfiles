# Overlay for the tools taken from numtide/llm-agents.nix, shared by the three
# builders. Add a package name from that flake to `tools` and it is installed
# on every machine (by ../modules/home/packages.nix) and replaces the nixpkgs
# package of the same name. Builds come from the cache in ./cache.nix.
llm-agents:

let
  tools = [
    "claude-code"
    "codex"
    "fx"
    "herdr"
    "pi"
  ];
in
final: prev:
let
  packages = builtins.listToAttrs (map
    (name: {
      inherit name;
      value = llm-agents.packages.${prev.stdenv.hostPlatform.system}.${name};
    })
    tools);
in
packages // { llm-agents = packages; }
