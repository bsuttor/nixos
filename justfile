# List available recipes
default:
    @just --list --unsorted --justfile {{justfile()}}

# Update flake inputs, switch home-manager, then commit and push flake.lock
upgrade: update switch
    #!/usr/bin/env bash
    set -euo pipefail
    cd {{justfile_directory()}}
    if git diff --quiet -- flake.lock; then
        echo "flake.lock unchanged, nothing to commit"
        exit 0
    fi
    git commit -m "chore: update flake" -- flake.lock
    git push

# Update flake inputs (flake.lock)
update:
    nix flake update --flake {{justfile_directory()}}

# Build and activate the home-manager configuration
switch:
    home-manager switch --flake {{justfile_directory()}}#$USER
