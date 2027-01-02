# Claude Code harness. STUB: defines how a job would call Claude Code.
# Nothing runs this yet; there is no runner.
#
# Interface, the same for every harness:
#   package  the program, pinned by this flake's nixpkgs
#   command  { prompt, model, maxTurns } -> argv list
#   result   what the run leaves behind for the gates and the log
{ pkgs }:
{
  package = pkgs.claude-code;   # unfree: the caller must allow it

  command = { prompt, model, maxTurns }: [
    "${pkgs.claude-code}/bin/claude"
    "--print" prompt                 # prompt in, non-interactive
    "--model" model
    "--max-turns" (toString maxTurns)
    "--output-format" "stream-json"  # result out, one JSON event per line
    "--verbose"
  ];

  result = {
    workdir = "the changed files in the job folder, checked by the gates";
    log = "stream-json on stdout";
  };

  # Not handled yet: login file, sandbox, timeout.
}
