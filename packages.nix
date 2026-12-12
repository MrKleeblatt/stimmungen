# Die Website ist eine einzige HTML-Datei ohne Build. Sie landet in share/stimmungen/ des
# Pakets, das Caddy ausliefert (`static = true` in flake.nix).
{ lib, ... }:
[
  {
    packageName = "stimmungen";
    src = lib.fileset.toSource {
      root = ./.;
      fileset = lib.fileset.unions [
        ./index.html
        ./CHANGELOG.md
        # Vorschaubild für Links (Open Graph), Favicon und Angaben für Suchmaschinen
        ./vorschau.png
        ./favicon.svg
        ./robots.txt
        ./sitemap.xml
      ];
    };
    build.command = "true";
    release = [
      "index.html"
      "CHANGELOG.md"
      "vorschau.png"
      "favicon.svg"
      "robots.txt"
      "sitemap.xml"
    ];
  }
]
