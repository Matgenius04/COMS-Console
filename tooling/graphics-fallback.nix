# Graphics driver lookup for Linux distros other than NixOS.
#
# Nix-built GTK/WebKit only looks for the EGL driver in /run/opengl-driver, which
# NixOS provides. On Ubuntu and others it finds none, WebKit's web process aborts
# with "Could not create default EGL display", and the launcher window stays blank.
# Source this script before starting the app to use nixpkgs' Mesa instead. It
# leaves the environment alone on NixOS and when the user already picked a driver.
{ ... }: {
  perSystem = { pkgs, ... }: {
    _module.args.graphicsFallback = pkgs.writeText "graphics-fallback.sh" ''
      if [ ! -e /run/opengl-driver ] \
        && [ -z "''${__EGL_VENDOR_LIBRARY_FILENAMES:-}" ] \
        && [ -z "''${__EGL_VENDOR_LIBRARY_DIRS:-}" ]; then
        export __EGL_VENDOR_LIBRARY_FILENAMES="${pkgs.mesa}/share/glvnd/egl_vendor.d/50_mesa.json"
        export GBM_BACKENDS_PATH="''${GBM_BACKENDS_PATH:-${pkgs.mesa}/lib/gbm}"
      fi
    '';
  };
}
