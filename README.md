# Agent Nix

Agent Nix is a spec-driven, Nix-pinned, sandboxed AI coding agent runner.

**Status: step zero: job file type-check only.** It reads and validates TOML job
files. It does not run any agent yet.

The job schema is declared in `options.nix`, and `examples/` contains one valid
job and several invalid ones.

## Checks

With Nix and flakes enabled:

```sh
nix flake check
```

Other flakes can use this flake as an input and call `agent-nix.lib.loadJob` on a
TOML file to get the validated job.
