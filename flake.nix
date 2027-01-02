{
  description = "Agent Nix: spec-driven, Nix-pinned, sandboxed AI coding agent runner";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/c844c734907996d0ba3628f9b4815934b41e6248";

  outputs = { self, nixpkgs }:
    let
      lib = nixpkgs.lib;
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      loadJob = path:
        let
          config = (lib.evalModules {
            modules = [
              ./options.nix
              # Treat the TOML strictly as data, not as module syntax.
              { config = builtins.fromTOML (builtins.readFile path); }
            ];
          }).config;
        in
        # Force every value so that any invalid field fails now.
        builtins.seq (builtins.toJSON config) config;

      # Load every *.toml file in a folder, keyed by file name without .toml.
      loadJobs = dir:
        lib.mapAttrs'
          (file: _: lib.nameValuePair (lib.removeSuffix ".toml" file) (loadJob (dir + "/${file}")))
          (lib.filterAttrs (file: type: type == "regular" && lib.hasSuffix ".toml" file) (builtins.readDir dir));

      mkRunner = import ./runner.nix { inherit pkgs lib; };
    in
    {
      lib = { inherit loadJob loadJobs mkRunner; };
      checks.${system} = import ./checks.nix { inherit pkgs lib loadJob mkRunner; };
    };
}
