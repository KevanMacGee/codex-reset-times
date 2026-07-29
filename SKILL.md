---
name: codex-reset-times
description: Retrieve current Codex reset-credit expiration dates and exact local expiration times. Use only when the user explicitly invokes $codex-reset-times to ask when their Codex resets expire; never trigger from ordinary conversation.
---

# Codex Reset Times

When explicitly invoked, run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$HOME\.agents\skills\codex-reset-times\scripts\Get-CodexResetTimes.ps1"
```

Display the script output directly.

Do not reveal, print, copy, summarize, or persist the access token or account ID from `auth.json`.

Do not modify `auth.json`.

Do not automatically invoke this skill based on ordinary conversation. Use it only when the user explicitly invokes `$codex-reset-times`.
