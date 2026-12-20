{ lib, stdenv, fetchFromGitHub, libx11, libxinerama, libxft, libxrender, libxcb, freetype, fontconfig }:

stdenv.mkDerivation (finalAttrs: {
  pname = "dwm-lukes";
  version = "6.5-unstable-2026-07-20";

  src = fetchFromGitHub {
    owner = "lukesmithxyz";
    repo = "dwm";
    rev = "ee3354d54a51a14449a9ba93fe978c8a3a66db45";
    hash = "sha256-fQyhMa4gDD6EXH0hLDwU8tU7X4KUsuRlQu8saaoxfVM=";
  };

  buildInputs = [ libx11 libxinerama libxft libxrender libxcb freetype fontconfig ];

  # config.mk hardcodes /usr paths; point it at the Nix store inputs.
  makeFlags = [
    "CC=cc"
    "PREFIX=${placeholder "out"}"
    "X11INC=${lib.getDev libx11}/include"
    "X11LIB=${lib.getLib libx11}/lib"
    "FREETYPEINC=${lib.getDev freetype}/include/freetype2"
  ];

  meta = {
    description = "Luke Smith's build of dwm (dynamic window manager), built from source";
    homepage = "https://github.com/lukesmithxyz/dwm";
    license = lib.licenses.mit;
    mainProgram = "dwm";
    platforms = lib.platforms.linux;
  };
})
