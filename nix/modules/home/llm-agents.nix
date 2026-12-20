{ inputs, pkgs, ... }:

let
  # Add a package name from numtide/llm-agents.nix here and it is installed on
  # every machine. Builds come from the cache in ../../lib/cache.nix.
  tools = [
    "claude-code"
    "codex"
    "fx"
    "herdr"
    "hermes-agent"
    "opencode"
    "pi"
  ];
in
{
  # ============================================================================
  # Coding Agents (numtide/llm-agents.nix)
  # ============================================================================

  home.packages = map
    (name: inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.${name})
    tools;
}
