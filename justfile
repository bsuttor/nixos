# List available recipes
default:
    @just --list --unsorted --justfile {{justfile()}}

# Update flake inputs, then switch home-manager
upgrade: update switch

# Update flake inputs (flake.lock)
update:
    nix flake update --flake {{justfile_directory()}}

# Build and activate the home-manager configuration
switch:
    home-manager switch --flake {{justfile_directory()}}#$USER
