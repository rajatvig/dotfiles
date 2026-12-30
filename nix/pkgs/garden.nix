{
  lib,
  fetchCrate,
  rustPlatform,
}:

rustPlatform.buildRustPackage rec {
  pname = "garden-tools";
  version = "2.8.0";

  src = fetchCrate {
    inherit pname version;
    hash = "sha256-XT6Q2S+8RKZbZLN4aC8afc7M38XoMF3fRZEF//yCbSA=";
  };

  cargoHash = "sha256-aWrHXruncJYudWhAXpRhmLyn3YlEmiUtQdtBIWtArWU=";

  # Skip tests - some fail in sandboxed build
  doCheck = false;

  meta = with lib; {
    description = "Garden grows and cultivates collections of Git trees";
    homepage = "https://gitlab.com/garden-rs/garden";
    changelog = "https://garden-rs.gitlab.io/changelog.html";
    license = licenses.mit;
    maintainers = [ ];
    mainProgram = "garden";
  };
}
