# Zen Browser NixOS Flake

> [!NOTE]
> **Canonical source:** This repository lives on our self-hosted (not public) Forgejo instance at **`git.turnerservices.cloud`**. Public mirrors on **GitHub**, **GitLab**, and **Codeberg** are **read-only**. I try to monitor the issues and discussions on these repositories as much as possible.

A simple Zen Browser Nix flake that was primarily copied from [this popular community flake](https://github.com/0xc000022070/zen-browser-flake) in an attempt to learn how to make my first flake. This flake is not home-manager compatible and does not have any customization features at this time. It project simply installs the latest binary from the [Zen Browser GitHub releases page](https://github.com/zen-browser/desktop/releases) to your system. I wanted to build a simple flake that I could trust to simply deliver the binary to my Nix systems. 

CI runs on my self hosted infrastructure to routinely check for the latest release version, and update this flake accordingly. Tracking this flake should keep Zen Browser up to date within a day or so.

## Usage

Below is a simple example of the usage of this flake. You can track this repo directly, and provide it as an overlay, making the package generally available as any other package would be under the package name: `zen-browser` 

```nix
{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    zen-browser = {
      url = "github:thadigus/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      };
  };

  outputs = { nixpkgs, zen-browser, ... }: {
    nixosConfigurations.myhost = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        { nixpkgs.overlays = [ zen-browser.overlays.default ]; }
        ({ pkgs, ... }: { environment.systemPackages = [ pkgs.zen-browser ]; })
      ];
    };
  };
}
```

### AI Disclosure

While AI was used routinely while writing this flake, the actual Nix files were written by me, and then reviewed and critqued by Claude to assist with my learning. The CI's `update.sh` was written entirely with AI, while I wrote the workflow files. It is my goal to responsibly use and disclose the use of LLM's in projects that I make available to the community.

### Contributions

I am happy to accept contributions to this repo, but AI use must be disclosed in PR's and issues.

### Issues

I monitor all of my repos across all three public mirrors for issues and discussions related to the work that I release. Feel free to ping me directly if I am needed.

