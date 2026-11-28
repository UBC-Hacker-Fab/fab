{
  lib,
  stdenv,

  craneLib,

  libxkbcommon,
  wayland,
  libGL,
  libX11,
  libXcursor,
  libXi,
  libXrandr,
}:
let
  runtimeLibs = [
    libxkbcommon
    wayland
    libGL
    libX11
    libXcursor
    libXi
    libXrandr
  ];

  craneArgs = {
    src = craneLib.cleanCargoSource ../.;
    strictDeps = true;
    inherit (craneLib.crateNameFromCargoToml { cargoToml = ../crates/gui/Cargo.toml; }) pname version;
    cargoExtraArgs = "--locked -p gui";
  };

  cargoArtifacts = craneLib.buildDepsOnly craneArgs;
in
craneLib.buildPackage (
  craneArgs
  // {
    inherit cargoArtifacts;
    passthru = { inherit runtimeLibs; };
    meta.mainProgam = "gui";
    postFixup = lib.optionalString (runtimeLibs != [ ]) ''
      patchelf --add-rpath ${lib.makeLibraryPath runtimeLibs} $out/bin/gui
    '';
  }
)
