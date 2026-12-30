{
  lib,
  fetchCrate,
  rustPlatform,
  sqlite,
}:

rustPlatform.buildRustPackage rec {
  pname = "ghr-cli";
  version = "0.9.2";

  src = fetchCrate {
    inherit pname version;
    hash = "sha256-0ppakxL6VkoyIXaLRQeGPojfFzKcd+cYJGMnlDq55+E=";
  };

  cargoHash = "sha256-DJ+6x7f6DtHRUg0K07JrkVjtfdmcR5yXqcYguIcnQOo=";

  buildInputs = [ sqlite ];

  doCheck = false;

  meta = with lib; {
    description = "A fast terminal dashboard for GitHub pull requests, issues, and notifications";
    homepage = "https://catcoding.me/ghr/";
    license = licenses.mit;
    maintainers = [ ];
    mainProgram = "ghr";
  };
}
