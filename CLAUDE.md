# Mac Security Audit Analyser

This project collects macOS system state via `collect-incident.sh` and then analyses the output for signs of compromise or suspicious activity.

## How to analyse

When given a directory path (e.g. `~/Desktop/incident-2026-04-01_21-35-00`), read **every** file in that directory and perform the full analysis below. Do not skip any file. Read them all before drawing conclusions.

## Analysis checklist

### 1. Processes (`ps_aux.txt`, `top_cpu_processes.txt`)
- Flag any process running from `/tmp`, `/var/tmp`, `/Users/*/Downloads`, `/Users/*/.local`, or any hidden directory (`.something/`)
- Flag processes with suspicious names: random strings, single-letter names, names mimicking system processes (e.g. `kworker`, `systemd` — these don't exist on macOS)
- Flag any process consuming abnormally high CPU or memory with no obvious explanation
- Flag processes running as root that are not standard macOS system processes
- Check for crypto miners (look for `xmrig`, `minergate`, or processes maxing CPU)
- Check for reverse shells (`bash -i`, `nc -e`, `python -c`, `/dev/tcp/`)

### 2. Network (`listening_ports.txt`, `all_open_network.txt`, `netstat_established_listen.txt`)
- Flag any process listening on an unexpected port (especially ports < 1024 that aren't standard services)
- Flag connections to known-bad IP ranges or unusual foreign IPs — note any IPs worth investigating
- Flag connections from processes that shouldn't need network access
- Flag any process with many established connections (C2 beaconing pattern)
- Check for DNS tunnelling indicators (unusual DNS traffic volume)
- List all non-Apple, non-standard listening services with their ports and PIDs

### 3. Persistence mechanisms (`launch-agents.txt`, `launch-daemons.txt`, `launch_dirs_listing.txt`, `launchctl_list.txt`)
- Flag any LaunchAgent/LaunchDaemon plist that is NOT from Apple or a known legitimate vendor
- Flag any plist pointing to binaries in user-writable locations (`/tmp`, `/Users/`, `/var/tmp`)
- Flag any launchctl job with a suspicious label (random strings, misspelled Apple names)
- Flag any plist with `RunAtLoad: true` combined with `KeepAlive: true` from non-Apple sources
- Cross-reference with the process list: is the persistence mechanism's target binary actually running?

### 4. System logs (`log_last24h.txt`, `log_filtered_install_auth.txt`)
- Flag any `sudo` usage by non-admin users or at unusual times
- Flag software installations (`install` events) that the user didn't initiate
- Flag authentication failures, especially repeated ones (brute force indicators)
- Flag any `auth` events related to SSH, screensharing, or remote access
- Flag TCC (Transparency, Consent, Control) bypass attempts
- Note any timestamps that cluster suspiciously (burst of activity at 3 AM, etc.)

### 5. Installed software (`applications_list.txt`, `brew_list.txt`, `pkgutil_pkgs.txt`)
- Flag any application that is not well-known or expected
- Flag recently installed packages (check modification dates in `applications_list.txt`)
- Flag any remote access tools (TeamViewer, AnyDesk, RustDesk, etc.) unless the user confirms they installed them
- Flag any known hacking tools (Metasploit, Cobalt Strike, etc.)

### 6. System integrity (`spctl_status.txt`, `system_extensions.txt`, `kextstat_nonapple.txt`, `profiles_status.txt`, `profiles_list.txt`)
- Flag if Gatekeeper (`spctl`) is disabled — this is a major red flag
- Flag any non-Apple kernel extensions or system extensions
- Flag any MDM profiles the user doesn't recognise
- Flag if SIP (System Integrity Protection) appears to be disabled

### 7. Network configuration (`hosts.txt`)
- Flag any entries in `/etc/hosts` beyond `localhost` and `broadcasthost`
- Flag entries redirecting known domains (ad servers redirecting is normal for ad blockers, but redirecting apple.com/google.com is suspicious)

### 8. Login history (`last_logins.txt`, `reboots.txt`, `whoami.txt`, `uptime.txt`)
- Flag logins at unusual times
- Flag logins from unexpected terminals or sources
- Flag if the system has been up for an unusually long time without reboots
- Cross-reference: does the user account match expected ownership?

## Output format

Structure your analysis as:

### Summary
A brief overall assessment: **Clean**, **Suspicious**, or **Likely compromised**, with a confidence level and one-paragraph explanation.

### Critical findings
Items that strongly indicate compromise. Each finding should include:
- **What**: what was found
- **Where**: which file and relevant line/entry
- **Why it matters**: why this is concerning
- **Recommended action**: what to do about it

### Warnings
Items that are unusual but may have legitimate explanations. Same format as critical findings but with a note on what the benign explanation could be.

### Informational
Notable but non-concerning observations (e.g. "Homebrew is installed with 47 packages, all appear legitimate").

### Recommended next steps
Concrete actions to take, ordered by priority.

## Important guidelines
- Do NOT produce false positives for standard macOS services (mDNSResponder, WindowServer, launchd, etc.)
- Do NOT flag standard Apple LaunchDaemons/LaunchAgents
- When in doubt about a process or service, say so explicitly rather than guessing
- If a file failed to collect (check `run.log` for WARN entries), note it as a gap in coverage
- Be thorough but precise — the user needs actionable findings, not noise
