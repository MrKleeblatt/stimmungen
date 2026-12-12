{
  description = "Historische Stimmungen hören";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    project.url = "git+https://codeberg.org/MrKleeblatt/project-flake";
  };

  outputs =
    {
      self,
      nixpkgs,
      project,
    }:
    project.lib.mkApp {
      inherit self nixpkgs;
      # Versionsnummer im Format <major>.<minor>.<patch>; einzige Stelle, die Tags heißen v<version>
      version = "1.1.0";

      name = "stimmungen";
      title = "Historische Stimmungen hören";
      forge = "github";

      # eine statische Seite: Caddy liefert share/stimmungen aus, es gibt keinen Dienst
      static = true;
      packages = ./packages.nix;

      smokeTest.requests = [
        {
          path = "/";
          expect = "<title>Historische Stimmungen hören</title>";
        }
      ];

      devShell =
        { pkgs, ... }:
        {
          # für `just serve` (serve.py)
          packages = [ pkgs.python3 ];
        };
    };
}
