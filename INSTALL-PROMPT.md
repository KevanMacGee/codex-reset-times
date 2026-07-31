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
