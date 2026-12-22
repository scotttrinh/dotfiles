{ lib
, stdenvNoCC
, fetchurl
, installShellFiles
, buildPackages
, versionCheckHook
, nix-update-script
}:

let
  platform =
    {
      aarch64-darwin = {
        name = "pnpm-darwin-arm64";
        hash = "sha256-sSJoDNKgxieFZ9AzGDSNS8cjb1nVG06HXuQzOGpt90c=";
      };
      x86_64-darwin = {
        name = "pnpm-darwin-x64";
        hash = "sha256-W1bzOJLl1kNDddk8qwsBAzPxafQ3lgVUGGf8qvt5JAw=";
      };
      # Static musl builds run anywhere, including NixOS, without patchelf.
      aarch64-linux = {
        name = "pnpm-linux-arm64-musl";
        hash = "sha256-uftyei0sgNEUoHi22a9Ttkx4ns7RDdlI5jISixc8yVs=";
      };
      x86_64-linux = {
        name = "pnpm-linux-x64-musl";
        hash = "sha256-xZJnpBZUaGStOnuUl8PVsBIRSn6URXBSSxX3GkB71v8=";
      };
    }.${stdenvNoCC.hostPlatform.system}
      or (throw "pnpm is not supported on ${stdenvNoCC.hostPlatform.system}");
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "pnpm";
  version = "12.30.1";

  src = fetchurl {
    url = "https://github.com/pnpm/pnpm/releases/download/v${finalAttrs.version}/${platform.name}.tar.gz";
    inherit (platform) hash;
  };

  sourceRoot = ".";

  nativeBuildInputs = [ installShellFiles ];

  installPhase = ''
    runHook preInstall

    install -Dm755 pnpm "$out/bin/pnpm"
    cp -r dist "$out/dist"

    runHook postInstall
  '';

  postInstall = lib.optionalString (stdenvNoCC.hostPlatform.emulatorAvailable buildPackages) (
    let
      emulator = stdenvNoCC.hostPlatform.emulator buildPackages;
    in
    ''
      installShellCompletion --cmd pnpm \
        --bash <(${emulator} $out/bin/pnpm completion bash) \
        --fish <(${emulator} $out/bin/pnpm completion fish) \
        --zsh <(${emulator} $out/bin/pnpm completion zsh)
    ''
  );

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Fast, disk space efficient package manager for JavaScript";
    homepage = "https://pnpm.io/";
    changelog = "https://github.com/pnpm/pnpm/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "pnpm";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [
      "aarch64-darwin"
      "x86_64-darwin"
      "aarch64-linux"
      "x86_64-linux"
    ];
    maintainers = with lib.maintainers; [
      Scrumplex
      gepbird
    ];
  };
})
