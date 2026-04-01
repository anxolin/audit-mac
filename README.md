# Mac Security Audit

Collect macOS system state and analyse it for signs of compromise, based on [How to Check if Your MacBook is Hacked](https://medium.com/@cyber.ds/how-to-check-if-your-macbook-is-hacked-17ab8b4d615e). The collection script automates the manual checks from the article, and Claude Code performs the analysis.

## Collect

Run the collection script (requires `sudo` for some checks):

```bash
./collect-incident.sh
```

This creates a timestamped directory on your Desktop with all the information described in [What it collects](#what-it-collects) section.

The script will also output the path of the directory, which we will need for analysing in the next step.

```
Results: /Users/alice/Desktop/incident-2026-04-01_21-28-57
```


## Analyse

Open Claude Code in this project directory and run the audit skill:

```bash
/audit ~/Desktop/incident-2026-04-01_21-28-57
```

This reads every collected file and produces a structured report with:
- **Summary** -- overall assessment (Clean / Suspicious / Likely compromised)
- **Critical findings** -- strong indicators of compromise
- **Warnings** -- unusual items that may have legitimate explanations
- **Informational** -- notable but non-concerning observations
- **Recommended next steps** -- prioritised actions to take

## What it collects

| Area | Files |
|------|-------|
| Identity & uptime | `whoami.txt`, `uptime.txt` |
| Login history | `last_logins.txt`, `reboots.txt` |
| Processes | `ps_aux.txt`, `top_cpu_processes.txt` |
| Network | `listening_ports.txt`, `all_open_network.txt`, `netstat_established_listen.txt` |
| Persistence | `launch-agents.txt`, `launch-daemons.txt`, `launch_dirs_listing.txt`, `launchctl_list.txt` |
| System logs | `log_last24h.txt`, `log_filtered_install_auth.txt` |
| Installed software | `applications_list.txt`, `brew_list.txt`, `pkgutil_pkgs.txt` |
| System integrity | `spctl_status.txt`, `system_extensions.txt`, `kextstat_nonapple.txt`, `profiles_status.txt`, `profiles_list.txt` |
| Network config | `hosts.txt` |
