# Tests for loadJob. Run with: nix flake check
{ pkgs, lib, loadJob, mkRunner }:
let
  validTOML = ''
    name = "hello"
    version = 1
    tools = [ "bash", "coreutils", "go" ]

    [harness]
    kind = "claude"
    model = "claude-sonnet-5-5"
    max_turns = 60
    timeout = "45m"

    [gates.build]
    run = "go build ./..."
    timeout = "5m"

    [gates.fmt]
    run = "gofmt -l ."
    timeout = "2m"
    pass_when = "no-output"

    [on_gate_fail]
    max_attempts = 2
  '';

  # Each broken job is the valid job with one line changed.
  invalid = {
    invalid-name          = [ ''name = "hello"'' ''name = "Bad Name"'' ];
    invalid-max-attempts  = [ "max_attempts = 2" "max_attempts = 3" ];
    invalid-unknown-field = [ "version = 1" "version = 1\nunknown_field = true" ];
    invalid-tool          = [ ''"go" ]'' ''"curl" ]'' ];
    invalid-timeout       = [ ''timeout = "45m"'' ''timeout = "45 minutes"'' ];
  };

  toFile = name: text: builtins.toFile "${name}.toml" text;

  invalidCheck = name: edit:
    let
      path = toFile name (builtins.replaceStrings [ (builtins.elemAt edit 0) ] [ (builtins.elemAt edit 1) ] validTOML);
      result = builtins.tryEval (builtins.deepSeq (loadJob path) true);
    in
    pkgs.runCommand name { } (
      if result.success then ''
        echo "${name} evaluated successfully, but it should have been rejected" >&2
        exit 1
      '' else ''
        touch "$out"
      ''
    );
in
{
  valid-job =
    let job = loadJob (toFile "valid" validTOML);
    in pkgs.writeText "valid-job.json" (builtins.toJSON job);
  # The runner script builds and passes shellcheck.
  runner = mkRunner (loadJob (toFile "valid" validTOML));
} // lib.mapAttrs invalidCheck invalid
