{
  lib,
  fetchCrate,
  rustPlatform,
  sqlite,
}:

rustPlatform.buildRustPackage rec {
  pname = "ghr-cli";
  version = "0.9.1";

  src = fetchCrate {
    inherit pname version;
    hash = "sha256-rDNDGrhzyRoUkOeje1OY7X/6jmPeAn/lktli++9pMTw=";
  };

  cargoHash = "sha256-si8sQXC/F6PYYgGh7PT3jxKmLBzmp3QzlH1szYerA4k=";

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
