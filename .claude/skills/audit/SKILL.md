---
name: audit
description: Analyse macOS security audit files for signs of compromise
user_invocable: true
arguments:
  - name: directory
    description: Path to the incident directory (e.g. ~/Desktop/incident-2026-04-01_21-35-00)
    required: true
---

You are performing a thorough macOS security audit on collected system data.

The user has provided the incident directory: `$ARGUMENTS`

## Steps

1. First, list all files in the directory with `ls -la $ARGUMENTS`
2. Read the `run.log` file first to check which collections succeeded or failed
3. Read **every single file** in the directory — do not skip any
4. Analyse all files following the detailed checklist in the project's CLAUDE.md
5. Cross-reference findings across files (e.g. a suspicious process in ps_aux.txt should be checked against network connections and persistence mechanisms)
6. Produce the structured output report as defined in CLAUDE.md (Summary, Critical findings, Warnings, Informational, Recommended next steps)

## Important

- Read ALL files before drawing any conclusions
- Be thorough but avoid false positives on standard macOS services
- When uncertain about a finding, say so explicitly
- The large log files (log_last24h.txt, log_filtered_install_auth.txt) may be very large — focus on anomalous entries
