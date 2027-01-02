# Turns a loaded job into a runnable script. Step two: gates only, no agent.
{ pkgs, lib }:
job:
let
  toolPkgs = {
    bash = pkgs.bash;
    coreutils = pkgs.coreutils;
    go = pkgs.go;
    git = pkgs.git;
    jq = pkgs.jq;
  };
  gateLine = name: gate: lib.escapeShellArgs [ "gate" name gate.timeout gate.pass_when gate.run ];
in
pkgs.writeShellApplication {
  name = job.name;
  text = ''
    # Only the job's tools are on PATH.
    export PATH=${lib.makeBinPath (map (t: toolPkgs.${t}) job.tools)}
    cd "''${1:-.}"
    failed=0

    gate() {
      local name=$1 limit=$2 pass_when=$3 cmd=$4 out rc
      echo "== gate $name: $cmd"
      if out=$(${pkgs.coreutils}/bin/timeout "$limit" ${pkgs.bash}/bin/bash -c "$cmd" 2>&1); then rc=0; else rc=$?; fi
      [ -n "$out" ] && printf '%s\n' "$out"
      if [ "$rc" -ne 0 ] || { [ "$pass_when" = no-output ] && [ -n "$out" ]; }; then
        echo "FAIL $name"; failed=1
      else
        echo "PASS $name"
      fi
    }

    ${lib.concatStringsSep "\n" (lib.mapAttrsToList gateLine job.gates)}

    if [ "$failed" -eq 0 ]; then echo "ALL GATES PASSED"; else echo "GATES FAILED"; exit 1; fi
  '';
}
