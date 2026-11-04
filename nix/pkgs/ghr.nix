{ lib, fetchCrate, rustPlatform }:

rustPlatform.buildRustPackage rec {
  pname = "ghr-cli";
  version = "0.8.1";

  src = fetchCrate {
    inherit pname version;
    hash = "sha256-fcE8RqQaTmAV+oEn/23asEmuyHX1Hr/0tpMYj5t3cPk=";
  };

  cargoHash = "sha256-PtnQVdW9yC2309047PFt/HXV1QyqNttZ0zJ8hocLRAo=";

  doCheck = false;

  meta = with lib; {
    description = "A fast terminal dashboard for GitHub pull requests, issues, and notifications";
    homepage = "https://catcoding.me/ghr/";
    license = licenses.mit;
    maintainers = [ ];
    mainProgram = "ghr";
  };
}
