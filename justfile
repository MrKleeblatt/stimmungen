# die Werkzeuge kommen aus der Devshell (`nix develop` oder direnv)

[private]
default:
    @just --list

# lokal ansehen, lädt bei jeder Änderung neu (http://127.0.0.1:8000/)
[group("Entwicklung")]
serve port="8000":
    python3 serve.py {{ port }}

# es gibt nichts zu bauen, die Seite ist index.html (`build.command` in packages.nix)
[group("Entwicklung")]
build:
    @true

# geführt bei der Forge (`forge` in flake.nix) anmelden; das Token speichert gh
[group("Forge")]
forge-login:
    nix run .#branch-protection -- login

# wer allein arbeitet, kann den eigenen Pull Request nicht freigeben: `just branch-protect 0`
# Schutzregel für master auf der Forge anlegen oder aktualisieren, meldet vorher an
[group("Forge")]
branch-protect approvals="1":
    nix run .#branch-protection -- protect --approvals {{ approvals }}

# die Schutzregeln des Repos
[group("Forge")]
protection-info:
    nix run .#branch-protection -- show

# Pull Requests (Workflow „Prüfen und bauen“): Paket, NixOS-Modul, HTTP/3, Formatierung, YAML
[group("CI/CD")]
ci:
    nix flake check -L

# die Release-Dateien in dist/ (<paket>[-<datei>]-<tag>), welche es sind, steht in packages.nix
# (`release`)
[group("CI/CD")]
dist:
    #!/usr/bin/env bash
    set -euo pipefail
    out=$(nix build --no-link --print-out-paths .#dist)
    mkdir -p dist
    find dist -mindepth 1 -delete
    cp "$out"/* dist/

# ist die Version höher als der letzte Tag? (Workflows „Prüfen und bauen“ und „Release“)
[group("CI/CD")]
release-check:
    nix run .#project-release -- check

# Tag v<version> setzen und Release mit den Dateien aus `just dist` anlegen (Workflow „Release“ nach jedem Merge, braucht RELEASE_TOKEN)
[group("CI/CD")]
release: release-check dist
    nix run .#project-release -- publish
