# Security

Use GitHub's private vulnerability reporting for a weakness in this tool, not a public issue. For browser vulnerabilities, report to the browser vendor instead. For an ordinary crash, report the browser version, Windows version, an approximate reproduction in normal use, whether it also happens in a clean profile, and non-sensitive error text.

Do not submit a browser profile, crash dump, cookies, passwords, browser history or credentials publicly. The tool has no telemetry or upload path.

## Boundaries

The tool creates a launcher in its own per-user directory and uses a blank profile. It does not grant an external agent access, remove enterprise policy, or provide a sandbox. Treat any agent attached to a browser as having access to that browser session. Do not sign into accounts or sync data unless that session's trust level is appropriate. Revert keeps profile data so it cannot silently delete user work.
