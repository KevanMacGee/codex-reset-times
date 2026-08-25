### Update: Within about 48 hours of me making this, OpenAI added the time to the settings in Codex, so this is obsolete. I'd like to think they copied me. You're welcome.

# Codex Reset Times

Codex will currently tell you what day your banked resets will expire, but they expire at the same time they were issued, not at midnight. Codex doesn't tell you when they were issued. This skill fixes that.

![Reset times window](reset-window.png)

This is a small Codex skill for displaying the exact local expiration dates and times of available Codex reset credits.

Codex normally shows the expiration date in the app but not the specific time of day. This skill reads the local Codex authentication information, requests the current reset-credit data, and formats the results in the computer's local time zone.

## Add the skill with Codex (recommended)

Open a new Codex task and choose whichever option you prefer:

- Copy and paste the complete prompt below.
- [Download INSTALL-PROMPT.md](INSTALL-PROMPT.md?raw=1), attach it to the task, and ask Codex to follow it.

Codex will create the skill in your user-level skills folder, verify the files, and tell you how to invoke it. You do not need to download or clone the rest of this repository.

```text
Create a user-level Codex skill named "codex-reset-times".

Store it here:

$HOME/.agents/skills/codex-reset-times/

The skill must contain:

1. SKILL.md
2. scripts/Get-CodexResetTimes.ps1

The skill should run only when I explicitly invoke it. Its purpose is to retrieve my current Codex reset-credit expiration dates and exact local expiration times.

In SKILL.md:

- Give it the name "codex-reset-times".
- State that it should be used when I ask to see when my Codex resets expire.
- Tell Codex to run this command:

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$HOME\.agents\skills\codex-reset-times\scripts\Get-CodexResetTimes.ps1"

- Display the script output directly.
- Do not reveal, print, copy, summarize, or persist the access token or account ID from auth.json.
- Do not modify auth.json.
- Do not automatically invoke this skill based on ordinary conversation; it should be explicitly invoked only.

Put the following complete PowerShell code in scripts/Get-CodexResetTimes.ps1:

$ErrorActionPreference = "Stop"

$authPath = Join-Path $env:USERPROFILE ".codex\auth.json"

if (-not (Test-Path $authPath)) {
    throw "Codex auth file not found at $authPath. Open Codex and make sure you are signed in."
}

$auth = Get-Content $authPath -Raw | ConvertFrom-Json
$token = $auth.tokens.access_token
$accountId = $auth.tokens.account_id

if (-not $token) {
    throw "No Codex access token was found. Sign out of Codex and sign back in."
}

$headers = @{
    Authorization = "Bearer $token"
    "OpenAI-Beta" = "codex-1"
    originator = "Codex Desktop"
}

if ($accountId) {
    $headers["ChatGPT-Account-ID"] = $accountId
}

$data = Invoke-RestMethod `
    -Uri "https://chatgpt.com/backend-api/wham/rate-limit-reset-credits" `
    -Headers $headers `
    -Method Get

function Convert-CodexTime($value) {
    if ($null -eq $value) {
        return $null
    }

    $text = [string]$value

    if ($text -match '^\d+$') {
        $number = [int64]$text

        if ($number -gt 100000000000) {
            return [DateTimeOffset]::FromUnixTimeMilliseconds($number).ToLocalTime()
        }

        return [DateTimeOffset]::FromUnixTimeSeconds($number).ToLocalTime()
    }

    return [DateTimeOffset]::Parse($text).ToLocalTime()
}

$available = if ($null -ne $data.available_count) {
    $data.available_count
} else {
    $data.availableCount
}

Write-Host ""
Write-Host "Codex resets available: $available"
Write-Host ""

$data.credits | ForEach-Object {
    $grantedRaw = if ($null -ne $_.granted_at) {
        $_.granted_at
    } else {
        $_.grantedAt
    }

    $expiresRaw = if ($null -ne $_.expires_at) {
        $_.expires_at
    } else {
        $_.expiresAt
    }

    $granted = Convert-CodexTime $grantedRaw
    $expires = Convert-CodexTime $expiresRaw

    [PSCustomObject]@{
        Status = $_.status

        Granted = if ($granted) {
            $granted.ToString("dddd, MMMM d, yyyy 'at' h:mm:ss tt zzz")
        } else {
            "Not provided"
        }

        Expires = if ($expires) {
            $expires.ToString("dddd, MMMM d, yyyy 'at' h:mm:ss tt zzz")
        } else {
            "Not provided"
        }
    }
} | Format-Table -AutoSize

After creating the files, verify their contents and tell me the exact invocation to use.
```

## Usage

Invoke the skill in Codex with:

```text
$codex-reset-times
```

It will display the number of available reset credits along with their granted and expiration times in your local time zone.

## Requirements

- Windows
- PowerShell
- Codex installed and signed in
- A local Codex authentication file at `.codex/auth.json`

## Security

This repo **does not** contain any of your secrets; the skill reads the existing secrets on your PC from the local Codex authentication file at runtime.

It does not:

- Store authentication tokens in this repository
- Print authentication tokens or account IDs
- Modify the Codex authentication file

Do not add your `.codex/auth.json` file or any copied authentication information to this repository.

## Note

This works as of July 29th, 2026. Updates to Codex by OpenAI have the potential to break it. But I use this frequently, so a fix should be forthcoming.

<details>
<summary>Alternative: download and install the repository files manually</summary>

If you prefer to use the files from this repository, clone or download it and place the required files in your personal Codex skills folder:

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

</details>
