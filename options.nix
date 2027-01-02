{ lib, ... }:
let
  inherit (lib) mkOption types;
  duration = types.strMatching "^[0-9]+[smh]$";
in
{
  options = {
    name = mkOption { type = types.strMatching "^[a-z0-9-]+$"; };
    version = mkOption { type = types.ints.between 1 1; };
    harness.kind = mkOption { type = types.enum [ "claude" "codex" ]; };
    harness.model = mkOption { type = types.nonEmptyStr; };
    harness.max_turns = mkOption { type = types.ints.between 1 200; };
    harness.timeout = mkOption { type = duration; };
    tools = mkOption { type = types.listOf (types.enum [ "bash" "coreutils" "go" "git" "jq" ]); };
    skills = mkOption {
      type = types.listOf (types.strMatching "^[A-Za-z0-9_-]+/[A-Za-z0-9_-]+$");
      default = [ ];
      description = "Skills as <flake input>/<skill folder>.";
    };
    gates = mkOption {
      type = types.attrsOf (types.submodule {
        options = {
          run = mkOption { type = types.nonEmptyStr; };
          timeout = mkOption { type = duration; };
          pass_when = mkOption {
            type = types.enum [ "exit-zero" "no-output" ];
            default = "exit-zero";
          };
        };
      });
    };
    on_gate_fail.max_attempts = mkOption {
      type = types.ints.between 1 2;
      default = 2;
      description = "Total number of attempts, including the first (2 means one retry).";
    };
  };
}
