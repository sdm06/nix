{ lib, stdenv, fetchFromGitHub, libx11, dwmblocks-scripts }:

stdenv.mkDerivation (finalAttrs: {
  pname = "dwmblocks-lukes";
  version = "0-unstable-2023-10-30";

  src = fetchFromGitHub {
    owner = "lukesmithxyz";
    repo = "dwmblocks";
    rev = "1c9744ac7ded4fff8171169bc0b9736f3acd4cfe";
    hash = "sha256-gT2PXaQ0VdqlA77jpoXBjuFM5UTuGiIZ5eYzXFVm9TU=";
  };

  buildInputs = [ libx11 ];

  makeFlags = [
    "CC=cc"
    "PREFIX=${placeholder "out"}"
  ];

  # The config.h status commands (sb-*) are provided by dwmblocks-scripts.
  meta = {
    description = "Luke Smith's build of dwmblocks, built from source";
    homepage = "https://github.com/lukesmithxyz/dwmblocks";
    license = lib.licenses.mit;
    mainProgram = "dwmblocks";
    platforms = lib.platforms.linux;
  };
})
