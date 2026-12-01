{
  lib,
  stdenv,
  stdenvNoCC,
  fetchFromGitHub,
  fetchurl,
}:

let
  zigPlatform =
    {
      aarch64-darwin = {
        name = "aarch64-macos";
        sha256 = "75f1bc7a1e9852f17ec9a0c1895f767c4ec56d46bc8a834920eece1d0359dd8d";
      };
      x86_64-darwin = {
        name = "x86_64-macos";
        sha256 = "9af07b20319fbd0c92ee46ad23e81d6a782b1aaea2cfb8dcbff35f1d2c7ddbb7";
      };
      aarch64-linux = {
        name = "aarch64-linux";
        sha256 = "a1546d5646eb184437918d6635ca6b762a0e889eac09cef720ee7a1ed3fe7795";
      };
      x86_64-linux = {
        name = "x86_64-linux";
        sha256 = "3581863e3cbcfd0fce0efc682ce7e9e93da96668a977791d356a26d2a7e9b17a";
      };
    }
    .${stdenvNoCC.hostPlatform.system}
      or (throw "zig 0.17.1 is not configured for ${stdenvNoCC.hostPlatform.system}");

  zig_0_17_1 = stdenvNoCC.mkDerivation {
    pname = "zig";
    version = "0.17.1";

    src = fetchurl {
      url = "https://ziglang.org/download/0.17.1/zig-${zigPlatform.name}-0.17.1.tar.xz";
      inherit (zigPlatform) sha256;
    };

    dontConfigure = true;
    dontBuild = true;
    dontFixup = true;

    installPhase = ''
      runHook preInstall
      mkdir -p "$out/bin" "$out/lib"
      cp -r lib/* "$out/lib/"
      install -Dm755 zig "$out/bin/zig"
      runHook postInstall
    '';
  };
in
stdenv.mkDerivation {
  pname = "fx-src";
  # PR #3257: feat/decision-model-provider
  version = "0-unstable-2026-12-01";

  src = fetchFromGitHub {
    owner = "vercel-labs";
    repo = "fx";
    rev = "f5ec969065e01d53455281bee636c45bbf250f49";
    hash = "sha256-KVdi3jlFAnvhhAErzEukvlb4KYguBaqqQB1MX6YIZ64=";
  };

  nativeBuildInputs = [ zig_0_17_1 ];

  dontConfigure = true;

  buildPhase = ''
    runHook preBuild

    export HOME="$TMPDIR"
    export ZIG_GLOBAL_CACHE_DIR="$TMPDIR/zig-cache"
    zig build -Doptimize=ReleaseSafe

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -Dm755 zig-out/bin/fx "$out/bin/fx"

    runHook postInstall
  '';

  meta = {
    description = "Vercel fx CLI (built from source)";
    homepage = "https://github.com/vercel-labs/fx";
    mainProgram = "fx";
    platforms = [
      "aarch64-darwin"
      "x86_64-darwin"
      "aarch64-linux"
      "x86_64-linux"
    ];
  };
}
