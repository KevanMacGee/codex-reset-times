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
