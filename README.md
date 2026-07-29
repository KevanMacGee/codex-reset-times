# Codex Reset Times

Codex will currently tell you what day your banked resets will expire, but they expire at the same time they were issued, not at midnight. Codex doesn't tell you when they were issued. This skill fixes that.
![](C:\Users\USERNAME\.agents\skills\codex-reset-times\reset-window.png)

This is a small Codex skill for displaying the exact local expiration dates and times of available Codex reset credits.

Codex normally shows the expiration date in the app but not the specific time of day. This skill reads the local Codex authentication information, requests the current reset-credit data, and formats the results in the computer's local time zone.

## Requirements

- Windows
- PowerShell
- Codex installed and signed in
- A local Codex authentication file at `.codex/auth.json`

## Security

This repo **does not*** contain any of your secrets, it reads the existing secrets on your PC. The script reads the existing local Codex authentication file at runtime. 

It does not:

- Store authentication tokens in this repository
- Print authentication tokens or account IDs
- Modify the Codex authentication file

Do not add your `.codex/auth.json` file or any copied authentication information to this repository.

## Note

This works as of July 29th, 2026. Updates to Codex by OpenAI have have the potential to beak it. But I use this frequently so a fix should be forthcoming.

## Installation

Clone or download this repository into your personal Codex skills folder:

```text
C:\Users\YOUR-NAME\.agents\skills\codex-reset-times
```

The resulting folder should contain:

```text
codex-reset-times/
├── SKILL.md
└── scripts/
    └── Get-CodexResetTimes.ps1
```

Restart Codex if the skill does not appear immediately.

## Usage

Invoke the skill in Codex with:

```text
$codex-reset-times
```

It will display the number of available reset credits along with their granted and expiration times in your local time zone.

## 
