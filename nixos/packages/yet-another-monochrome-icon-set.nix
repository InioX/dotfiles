{
  lib,
  stdenv,
  fetchzip,
}:
stdenv.mkDerivation {
  pname = "yet-another-monochrome-icon-set";
  version = "latest";

  src = fetchzip {
    url = "https://bitbucket.org/dirn-typo/yet-another-monochrome-icon-set/get/main.zip";
    sha256 = "sha256-U5AjqvHWBBP9A0VEukqt79IOP7EC3ZzH5+C7gH2P6nY=";
  };

  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/icons/Yet-Another-Monochrome
    cp -r * $out/share/icons/Yet-Another-Monochrome/
    runHook postInstall
  '';

  meta = {
    description = "Yet Another Monochrome icon set";
    platforms = lib.platforms.all;
  };
}
