{ lib, stdenv, fetchFromGitHub, libx11, libxinerama, libxft, libxrender, freetype, fontconfig }:

stdenv.mkDerivation (finalAttrs: {
  pname = "dmenu-lukes";
  version = "5.0-unstable-2022-10-22";

  src = fetchFromGitHub {
    owner = "lukesmithxyz";
    repo = "dmenu";
    rev = "c1819f18c07df6984bbfd2ca7207295eec85806f";
    hash = "sha256-QcnsD8h0uDjttqOHZwMWVA3Qp1eH/og5RrSeopnMILM=";
  };

  buildInputs = [ libx11 libxinerama libxft libxrender freetype fontconfig ];

  makeFlags = [
    "CC=cc"
    "PREFIX=${placeholder "out"}"
    "X11INC=${lib.getDev libx11}/include"
    "X11LIB=${lib.getLib libx11}/lib"
    "FREETYPEINC=${lib.getDev freetype}/include/freetype2"
  ];

  meta = {
    description = "Luke Smith's build of dmenu, built from source";
    homepage = "https://github.com/lukesmithxyz/dmenu";
    license = lib.licenses.mit;
    mainProgram = "dmenu";
    platforms = lib.platforms.linux;
  };
})
