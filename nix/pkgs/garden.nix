{
  lib,
  fetchCrate,
  rustPlatform,
}:

rustPlatform.buildRustPackage rec {
  pname = "garden-tools";
  version = "2.7.0";

  src = fetchCrate {
    inherit pname version;
    hash = "sha256-mHY70nDE4hYjbb87iWhT+29z0WpMn6X1/UooHdqIvTk=";
  };

  cargoHash = "sha256-dCa+ZMCytnjwhEHtn0+Wm8VmpJDXY1/oHIt33MlcYSc=";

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
