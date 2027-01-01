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

      invalid = [
        "invalid-name"
        "invalid-max-attempts"
        "invalid-unknown-field"
        "invalid-tool"
        "invalid-timeout"
      ];

      invalidCheck = name:
        let
          result = builtins.tryEval (
            let job = loadJob (./examples + "/${name}.toml");
            in builtins.deepSeq job true
          );
        in
        pkgs.runCommand name { } (
          if result.success then ''
            echo "${name}.toml evaluated successfully, but it should have been rejected" >&2
            exit 1
          '' else ''
            touch "$out"
          ''
        );
    in
    {
      lib = { inherit loadJob; };

      checks.${system} = {
        valid-job =
          let job = loadJob ./examples/valid.toml;
          in pkgs.runCommand "valid-job" {
            jobJSON = builtins.toJSON job;
            passAsFile = [ "jobJSON" ];
          } ''
            cp "$jobJSONPath" "$out"
          '';
      } // lib.listToAttrs (map (name: lib.nameValuePair name (invalidCheck name)) invalid);
    };
}
