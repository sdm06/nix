{ lib, stdenv, fetchFromGitHub, pkg-config, ncurses, libx11, libxft, libxrender, freetype, fontconfig, harfbuzz }:

stdenv.mkDerivation (finalAttrs: {
  pname = "st-lukes";
  version = "0.8.5-unstable-2026-04-10";

  src = fetchFromGitHub {
    owner = "lukesmithxyz";
    repo = "st";
    rev = "48b8ee6e181643800fe83353ec554f503020a8fa";
    hash = "sha256-XFf48+6I3IHcRKGHRJIJb9u2sTKWyuWTb5lN+BILYYc=";
  };

  buildInputs = [ libx11 libxft libxrender freetype fontconfig harfbuzz ];
  nativeBuildInputs = [ pkg-config ncurses ];

  makeFlags = [
    "CC=cc"
    "X11INC=${lib.getDev libx11}/include"
    "X11LIB=${lib.getLib libx11}/lib"
  ];

  # config.mk uses pkg-config for fontconfig/freetype/harfbuzz, so only the
  # install step is overridden (writes terminfo into $out instead of $HOME).
  installPhase = ''
    runHook preInstall
    install -Dm755 st "$out/bin/st"
    install -Dm755 st-copyout "$out/bin/st-copyout"
    install -Dm755 st-urlhandler "$out/bin/st-urlhandler"
    install -Dm644 st.1 "$out/share/man/man1/st.1"
    mkdir -p "$out/share/terminfo"
    tic -sx -o "$out/share/terminfo" st.info
    runHook postInstall
  '';

  meta = {
    description = "Luke Smith's build of st (simple terminal), built from source";
    homepage = "https://github.com/lukesmithxyz/st";
    license = lib.licenses.mit;
    mainProgram = "st";
    platforms = lib.platforms.linux;
  };
})
