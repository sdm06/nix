final: prev: {
  dwm-lukes = final.callPackage ./dwm.nix { };
  st-lukes = final.callPackage ./st.nix { };
  dmenu-lukes = final.callPackage ./dmenu.nix { };
  dwmblocks-lukes = final.callPackage ./dwmblocks.nix { };
  dwmblocks-scripts = final.callPackage ./dwmblocks-scripts.nix { };
}
