{ sketchybar
, fetchFromGitHub
,
}:

sketchybar.overrideAttrs (_: {
  # FelixKratz/SketchyBar#892: follow auto-hidden menu bar reveal on macOS 27
  version = "2.24.1-unstable-2026-11-19";

  src = fetchFromGitHub {
    owner = "just-joshing";
    repo = "SketchyBar";
    rev = "527f407d40f3364366e34914a4b5a1950ace1feb";
    hash = "sha256-gfg26Wyk5hkfeu5iYa0E1t4Fq6JqQDhcXV81YzPAoT8=";
  };

  # `sketchybar --version` reports the upstream base version (2.24.1).
  doInstallCheck = false;
})
