{ ... }:

{
  # ============================================================================
  # Company Homebrew tap, merged into the upstream homebrew lists (nix-darwin)
  # ============================================================================

  homebrew = {
    taps = [
      {
        name = "example-org/tap";
        trusted = true; # Homebrew >= 6 refuses untrusted third-party taps in `brew bundle`
      }
    ];

    brews = [
      "example-org/tap/internal-cli" # tooling only published through the company tap
    ];
  };
}
