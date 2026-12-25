<#
.SYNOPSIS
Safely configures Xendit Test Mode credentials in backend\.env using masked terminal input.
Preserves all existing DATABASE_URL, REDIS_URL, JWT, Gemini, and payment settings.
Never echoes secret values to stdout or logs.
#>
$ErrorActionPreference = 'Stop'

$backendDir = Split-Path -Parent $PSScriptRoot
$envPath = Join-Path $backendDir '.env'

if (-not (Test-Path -LiteralPath $envPath)) {
  throw "Could not find .env file at $envPath"
}

function ConvertFrom-SecureStringPlain {
  param([System.Security.SecureString]$SecureValue)
  if ($null -eq $SecureValue -or $SecureValue.Length -eq 0) {
    return ''
  }
  $bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($SecureValue)
  try {
    return [System.Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr).Trim()
  } finally {
    [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
  }
}

function Format-Masked {
  param([string]$Value)
  if ([string]::IsNullOrWhiteSpace($Value)) {
    return 'PENDING (not set)'
  }
  if ($Value.Length -le 8) {
    return "SET (len=$($Value.Length), masked)"
  }
  $prefix = $Value.Substring(0, [Math]::Min(16, $Value.Length - 4))
  $suffix = $Value.Substring($Value.Length - 4)
  return "$prefix****$suffix (len=$($Value.Length))"
}

function Upsert-EnvKey {
  param(
    [System.Collections.Generic.List[string]]$Lines,
    [string]$Key,
    [string]$Value
  )
  for ($i = 0; $i -lt $Lines.Count; $i++) {
    if ($Lines[$i] -match "^\s*$([Regex]::Escape($Key))\s*=") {
      $Lines[$i] = "$Key=$Value"
      return
    }
  }
  $Lines.Add("$Key=$Value")
}

Write-Host ''
Write-Host '=== Wardrobe Sense: Xendit Test Mode Credential Setup ===' -ForegroundColor Cyan
Write-Host 'Input is masked. Press Enter without typing to keep an existing value.'
Write-Host 'Live keys (xnd_production_*) are blocked; only Test Mode keys (xnd_development_*) are accepted.'
Write-Host ''

$secSecretKey = Read-Host -Prompt 'Enter XENDIT_SECRET_KEY (xnd_development_...)' -AsSecureString
$plainSecretKey = ConvertFrom-SecureStringPlain $secSecretKey

if (-not [string]::IsNullOrWhiteSpace($plainSecretKey)) {
  if ($plainSecretKey.StartsWith('xnd_production_')) {
    throw 'Rejected: Live Xendit secret keys (xnd_production_*) are strictly disallowed. Use a Test Mode key (xnd_development_*).'
  }
  if (-not $plainSecretKey.StartsWith('xnd_development_')) {
    throw 'Rejected: XENDIT_SECRET_KEY must start with xnd_development_.'
  }
}

$secCallbackToken = Read-Host -Prompt 'Enter XENDIT_CALLBACK_TOKEN (from Xendit Dashboard -> Webhooks, or Enter to defer)' -AsSecureString
$plainCallbackToken = ConvertFrom-SecureStringPlain $secCallbackToken

$rawLines = Get-Content -LiteralPath $envPath -Encoding UTF8
$lines = [System.Collections.Generic.List[string]]::new()
foreach ($l in $rawLines) { $lines.Add($l) }

# Enforce safe non-secret defaults without overwriting existing settings
$existingMap = @{}
foreach ($l in $lines) {
  $t = $l.Trim()
  if ($t -and -not $t.StartsWith('#') -and $t.Contains('=')) {
    $idx = $t.IndexOf('=')
    $k = $t.Substring(0, $idx).Trim()
    $v = $t.Substring($idx + 1).Trim()
    $existingMap[$k] = $v
  }
}

if (-not $existingMap.ContainsKey('PAYMENT_PROVIDER') -or [string]::IsNullOrWhiteSpace($existingMap['PAYMENT_PROVIDER'])) {
  Upsert-EnvKey -Lines $lines -Key 'PAYMENT_PROVIDER' -Value 'MOCK'
}
if (-not $existingMap.ContainsKey('XENDIT_MODE') -or [string]::IsNullOrWhiteSpace($existingMap['XENDIT_MODE'])) {
  Upsert-EnvKey -Lines $lines -Key 'XENDIT_MODE' -Value 'test'
}
if (-not $existingMap.ContainsKey('XENDIT_BASE_URL') -or [string]::IsNullOrWhiteSpace($existingMap['XENDIT_BASE_URL'])) {
  Upsert-EnvKey -Lines $lines -Key 'XENDIT_BASE_URL' -Value 'https://api.xendit.co'
}
if (-not [string]::IsNullOrWhiteSpace($plainSecretKey)) {
  Upsert-EnvKey -Lines $lines -Key 'XENDIT_SECRET_KEY' -Value $plainSecretKey
  $existingMap['XENDIT_SECRET_KEY'] = $plainSecretKey
}
if (-not [string]::IsNullOrWhiteSpace($plainCallbackToken)) {
  Upsert-EnvKey -Lines $lines -Key 'XENDIT_CALLBACK_TOKEN' -Value $plainCallbackToken
  $existingMap['XENDIT_CALLBACK_TOKEN'] = $plainCallbackToken
}

$utf8NoBom = [System.Text.UTF8Encoding]::new($false)
[System.IO.File]::WriteAllLines($envPath, $lines, $utf8NoBom)

# Clear in-memory copies
$plainSecretKey = $null
$plainCallbackToken = $null

Write-Host ''
Write-Host 'Updated backend\.env safely. Current Xendit/Payment status (masked):' -ForegroundColor Green
foreach ($checkKey in @('PAYMENT_PROVIDER', 'XENDIT_MODE', 'XENDIT_BASE_URL', 'XENDIT_SECRET_KEY', 'XENDIT_CALLBACK_TOKEN', 'XENDIT_SUCCESS_RETURN_URL', 'XENDIT_CANCEL_RETURN_URL')) {
  $val = ''
  foreach ($l in $lines) {
    if ($l -match "^\s*$([Regex]::Escape($checkKey))\s*=(.*)$") {
      $val = $Matches[1].Trim()
      break
    }
  }
  if ($checkKey -in @('XENDIT_SECRET_KEY', 'XENDIT_CALLBACK_TOKEN')) {
    Write-Host ("  {0} = {1}" -f $checkKey, (Format-Masked $val))
  } else {
    $disp = if ([string]::IsNullOrWhiteSpace($val)) { 'PENDING (not set)' } else { $val }
    Write-Host ("  {0} = {1}" -f $checkKey, $disp)
  }
}
Write-Host ''
