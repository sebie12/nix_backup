{
      inputs = {
        nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
        antigravity-nix = {
  		url = "github:jacopone/antigravity-nix";
          inputs.nixpkgs.follows = "nixpkgs";
        };
        glyph-sddm = {
          url = "github:sebie12/sddm-theme";
          flake = false;
        };
      };

      outputs = { self, nixpkgs, antigravity-nix, glyph-sddm, ... }: {
        nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
	  modules = [
            ./configuration.nix
            ({ pkgs, ... }: {
  		nixpkgs.overlays = [ antigravity-nix.overlays.default ];
              nixpkgs.config.allowUnfree = true;
  		environment.systemPackages = with pkgs; [
		google-antigravity-cli
  		(runCommand "glyph-sddm" { } ''
  		  mkdir -p $out/share/sddm/themes/glyph-sddm
    		  cp -r ${glyph-sddm}/* $out/share/sddm/themes/glyph-sddm/
                '')
              ];

              services.displayManager.sddm = {
                enable = true;
                theme = "glyph-sddm";
              };
            })
          ];
	};
      };
    }
