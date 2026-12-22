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
        hash = "sha256-NEdwK0I7dzEaESBH+d/fvHzYiFp6i9nbwez4WL/qfJo=";
      };
      x86_64-darwin = {
        name = "macos-x86_64";
        hash = "sha256-WjQSJn14F+ZZJD1g4OElIhquHeL9WVV8a7vfzDqGEd0=";
      };
      aarch64-linux = {
        name = "linux-aarch64";
        hash = "sha256-aeVH4vxcfCmxV22/3vdRw+Rpwa539NMpK9kmpqit1QQ=";
      };
      x86_64-linux = {
        name = "linux-x86_64";
        hash = "sha256-5Hkc81v1bE/wepBFrCOCTdt0JWmKlXb3EiwwZAaUvOg=";
      };
    }
    .${stdenvNoCC.hostPlatform.system}
      or (throw "fx is not supported on ${stdenvNoCC.hostPlatform.system}");
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "fx";
  version = "0.0.21";
  rev = "ab34bf087aded3f0b22b9972b0e03efc00636303";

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
