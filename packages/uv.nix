{ pkgs
, rust-bin
,
}:

let
  rustToolchain = rust-bin.stable."1.100.0".default;
  rustPlatform = pkgs.makeRustPlatform {
    cargo = rustToolchain;
    rustc = rustToolchain;
  };
in
pkgs.callPackage
  (
    { fetchFromGitHub
    , lib
    , rustPlatform
    , stdenv
    , versionCheckHook
    , installShellFiles
    , pkg-config
    , buildPackages
    , python3Packages
    , nix-update-script
    , aws-lc
    , rust-jemalloc-sys
    , zstd
    ,
    }:

    rustPlatform.buildRustPackage (finalAttrs: {
      pname = "uv";
      version = "0.13.10";

      src = fetchFromGitHub {
        owner = "astral-sh";
        repo = "uv";
        tag = finalAttrs.version;
        hash = "sha256-PPYR8hJ2qu6Nx+v1sx+dWb0GjafgSzEHBqsZ60FgnC8=";
      };

      cargoHash = "sha256-gPfVo5e0UAHH9xPEdmHSmZOFfFPKQG3MNc/ZoPwuWEI=";

      buildInputs = [
        aws-lc
        rust-jemalloc-sys
        zstd
      ];

      nativeBuildInputs = [
        installShellFiles
        pkg-config
      ];

      cargoBuildFlags = [
        "--package"
        "uv"
      ];

      doCheck = false;

      postInstall = lib.optionalString (stdenv.hostPlatform.emulatorAvailable buildPackages) (
        let
          emulator = stdenv.hostPlatform.emulator buildPackages;
        in
        ''
          installShellCompletion --cmd uv \
            --bash <(${emulator} $out/bin/uv generate-shell-completion bash) \
            --fish <(${emulator} $out/bin/uv generate-shell-completion fish) \
            --zsh <(${emulator} $out/bin/uv generate-shell-completion zsh)
        ''
      );

      nativeInstallCheckInputs = [ versionCheckHook ];
      versionCheckProgramArg = "--version";
      doInstallCheck = true;

      passthru = {
        tests.uv-python = python3Packages.uv;
        updateScript = nix-update-script { };
      };

      meta = {
        description = "Extremely fast Python package installer and resolver, written in Rust";
        longDescription = ''
          `uv` manages project dependencies and environments, with support for lockfiles, workspaces, and more.

          Due to `uv`'s (over)eager fetching of dynamically-linked Python executables,
          as well as vendoring of dynamically-linked libraries within Python modules distributed via PyPI,
          NixOS users can run into issues when managing Python projects.
          See the Nixpkgs Reference Manual entry for `uv` for information on how to mitigate these issues:
          https://nixos.org/manual/nixpkgs/unstable/#sec-uv.

          For building Python projects with `uv` and Nix outside of nixpkgs, check out `uv2nix` at https://github.com/pyproject-nix/uv2nix.
        '';
        homepage = "https://github.com/astral-sh/uv";
        changelog = "https://github.com/astral-sh/uv/blob/${finalAttrs.version}/CHANGELOG.md";
        license = with lib.licenses; [
          asl20
          mit
        ];
        maintainers = with lib.maintainers; [
          bengsparks
          GaetanLepage
          prince213
        ];
        mainProgram = "uv";
        broken = stdenv.buildPlatform.is32bit;
      };
    })
  )
{ inherit rustPlatform; }
