#!/bin/bash

set -u
umask 077

TS="$(date +%F_%H-%M-%S)"
OUTDIR="~/Desktop/incident-$TS"
LOGFILE="$OUTDIR/run.log"

mkdir -p "$OUTDIR" || {
  echo "Failed to create output directory: $OUTDIR" >&2
  exit 1
}

log() {
  printf '[%s] %s\n' "$(date '+%F %T')" "$*" | tee -a "$LOGFILE"
}

run_cmd() {
  local name="$1"
  shift

  log "START  $name"

  (
    echo "# Command: $*"
    echo "# Started: $(date '+%F %T')"
    echo
    "$@"
    status=$?
    echo
    echo "# Exit status: $status"
    echo "# Finished: $(date '+%F %T')"
    exit $status
  ) > "$OUTDIR/$name" 2>&1

  status=$?
  if [ $status -eq 0 ]; then
    log "OK     $name"
  else
    log "WARN   $name failed with exit status $status"
  fi
}

run_shell() {
  local name="$1"
  local cmd="$2"

  log "START  $name"

  (
    echo "# Command: $cmd"
    echo "# Started: $(date '+%F %T')"
    echo
    bash -lc "$cmd"
    status=$?
    echo
    echo "# Exit status: $status"
    echo "# Finished: $(date '+%F %T')"
    exit $status
  ) > "$OUTDIR/$name" 2>&1

  status=$?
  if [ $status -eq 0 ]; then
    log "OK     $name"
  else
    log "WARN   $name failed with exit status $status"
  fi
}

log "Collection started"
log "Output directory: $OUTDIR"

run_shell "whoami.txt" 'whoami; echo; id'
run_cmd   "uptime.txt" uptime
run_shell "last_logins.txt" 'last -n 20'
run_shell "reboots.txt" 'last reboot'
run_shell "top_cpu_processes.txt" 'ps aux | sort -nrk 3,3 | head -n 50'
run_cmd   "ps_aux.txt" ps aux

run_shell "launch-agents.txt" 'ls -la ~/Library/LaunchAgents'
run_shell "launch-daemons.txt" 'ls -la /Library/LaunchDaemons'
run_shell "launch_dirs_listing.txt" 'ls -la /Library/LaunchAgents /Library/LaunchDaemons /System/Library/LaunchDaemons ~/Library/LaunchAgents'

run_shell "listening_ports.txt" 'sudo lsof -iTCP -sTCP:LISTEN -P -n'
run_shell "all_open_network.txt" 'sudo lsof -i -P -n'
run_shell "netstat_established_listen.txt" "netstat -anv | egrep 'ESTABLISHED|LISTEN'"

run_shell "launchctl_list.txt" 'sudo launchctl list'

run_shell "log_last24h.txt" 'sudo log show --last 24h'
run_shell "log_filtered_install_auth.txt" 'sudo log show --predicate '\''eventMessage CONTAINS "install" OR eventMessage CONTAINS "auth" OR eventMessage CONTAINS "sudo"'\'' --last 7d'

run_shell "applications_list.txt" 'ls -la /Applications'
run_shell "brew_list.txt" 'if command -v brew >/dev/null 2>&1; then brew list; else echo "no brew"; fi'
run_shell "pkgutil_pkgs.txt" 'pkgutil --pkgs'
run_shell "hosts.txt" 'cat /etc/hosts'

run_shell "profiles_status.txt" 'sudo /usr/bin/profiles status -type enrollment 2>/dev/null'
run_shell "profiles_list.txt" 'sudo /usr/bin/profiles list -type configuration 2>/dev/null || echo "profiles command not available"'

run_shell "spctl_status.txt" 'spctl --status'
run_shell "system_extensions.txt" 'systemextensionsctl list 2>/dev/null'

run_shell "kextstat_nonapple.txt" 'if command -v kmutil >/dev/null 2>&1; then kmutil showloaded 2>/dev/null | grep -v "com.apple" || echo "No non-Apple kexts loaded, or output is restricted"; else kextstat 2>/dev/null | grep -v "com.apple" || echo "kextstat output may be restricted on Apple Silicon or no non-Apple kexts are loaded"; fi'

log "Collection complete"
log "Results saved in: $OUTDIR"

echo
echo "Done."
echo "Results: $OUTDIR"
echo "Run log: $LOGFILE"
