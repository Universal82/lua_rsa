{ pkgs ? import <nixpkgs> {} }:

pkgs.mkShell {
    NIX_LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath [
    pkgs.stdenv.cc.cc
    # Add any other libraries the extension complains about here
  ];
  NIX_LD = pkgs.lib.fileContents "${pkgs.stdenv.cc}/nix-support/dynamic-linker";

  buildInputs = [
    (pkgs.lua.withPackages (ps: with ps; [
      luafilesystem
      luasocket
    ]))
  ];
  
}
