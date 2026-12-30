# Mekh OS

Are you tired of MacOS? Then try Mekh OS!

It's based off of NixOS, and is currently a **work in progress**!

Unlike other operating systems, the entire image is pinned down in declarative
configs (`.nix` files). I named it after the Armenian word մեխ (_mekh_, "nail"),
since everything should be nailed down.

<p align="center">
  <img src="images/mekh_os.jpg" alt="A nail sticking out of a block of wood" width="300">
</p>

<p align="center">
  <sub><a href="https://commons.wikimedia.org/wiki/File:Nail_in_a_block_of_wood.jpg">"Nail in a block of wood"</a> by Marcos André, <a href="https://creativecommons.org/licenses/by/2.0">CC BY 2.0</a>, cropped to a square.</sub>
</p>

## Commands

```bash
# Rebuild. Switch. And active on next login.
sudo nixos-rebuild switch --flake .#

# Rebuild. Test. Ephemeral.
sudo nixos-rebuild test --flake .#

# List Generations
nix profile history --profile /nix/var/nix/profiles/system

# Delete all but the current generation:
sudo nix profile wipe-history --profile /nix/var/nix/profiles/system

# Only keep generations from the last 7 days:
sudo nix profile wipe-history --profile /nix/var/nix/profiles/system --older-than 7d
```
