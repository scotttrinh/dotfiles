{
  lib,
  stdenvNoCC,
  fetchurl,
}:

let
  platform =
    {
      aarch64-darwin = {
        name = "macos-aarch64";
        hash = "sha256-PkfLlFwdTlGwPupiL3RIyKzXguAD1VeFafFjcQ4++sQ=";
      };
      x86_64-darwin = {
        name = "macos-x86_64";
        hash = "sha256-3Xsjdp+vog2f3zT2yTp8vxykQ7dJ/fZyDeAe/SPejuY=";
      };
      aarch64-linux = {
        name = "linux-aarch64";
        hash = "sha256-DzMBG+fP6RVwFHrpm2xxUtayNcwI9ucMJho1e4/xZCY=";
      };
      x86_64-linux = {
        name = "linux-x86_64";
        hash = "sha256-kjS11DkOxK3A33S/u/r+4TZH3s7gCKFHFJWk5VNUOUg=";
      };
    }
    .${stdenvNoCC.hostPlatform.system}
      or (throw "fx is not supported on ${stdenvNoCC.hostPlatform.system}");
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "fx";
  version = "0.0.18";
  rev = "33c209f1ef6870a581b5ce0534942cbbaee58b13";

  src = fetchurl {
    url = "https://releases.fx.sh/dev/${finalAttrs.rev}/fx-${platform.name}.tar.gz";
    inherit (platform) hash;
  };

  sourceRoot = ".";

  installPhase = ''
    runHook preInstall

    install -Dm755 fx "$out/bin/fx"

    runHook postInstall
  '';

  meta = {
    description = "Vercel private fx CLI";
    homepage = "https://cdn.fx.labs.vercel.dev/install.sh";
    license = lib.licenses.unfree;
    mainProgram = "fx";
    platforms = [
      "aarch64-darwin"
      "x86_64-darwin"
      "aarch64-linux"
      "x86_64-linux"
    ];
  };
})
