# Claude Code harness (stub, not wired in yet).
# Maps a job's harness settings to the command that launches Claude Code.
{ pkgs }:
{
  package = pkgs.claude-code; # unfree: the caller must allow it

  command = { prompt, model, maxTurns }: [
    "${pkgs.claude-code}/bin/claude"
    "--print" prompt
    "--model" model
    "--max-turns" (toString maxTurns)
    "--output-format" "stream-json"
    "--verbose"
  ];
}
