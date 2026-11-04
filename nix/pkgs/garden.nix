{ lib, fetchCrate, rustPlatform }:

rustPlatform.buildRustPackage rec {
  pname = "garden-tools";
  version = "2.6.0";

  src = fetchCrate {
    inherit pname version;
    hash = "sha256-WELcI+IUXEWUmZPOMW0LV8NcYUBy/FFVPPcOF2OwyDU=";
  };

  cargoHash = "sha256-KZmnGosMxsT+aF+G/uAU+AdKpr8PQbEIj0dF1wxA1P8=";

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
