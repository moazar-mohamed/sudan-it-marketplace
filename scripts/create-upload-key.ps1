# Creates the Google Play upload key for the app. Run it yourself: you type the
# password here and it stays on this computer.
param(
  [string]$KeyDir = (Join-Path $env:USERPROFILE 'sictm-keys'),
  [string]$PropertiesPath = (Join-Path (Split-Path $PSScriptRoot -Parent) 'android\key.properties'),
  [string]$Keytool = 'C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe'
)
$ErrorActionPreference = 'Stop'
$store = Join-Path $KeyDir 'sictm-upload.jks'
$fingerprints = Join-Path $KeyDir 'sictm-upload-fingerprints.txt'

if (-not (Test-Path $Keytool)) { Write-Host "keytool was not found: $Keytool"; exit 1 }
if (Test-Path $store) { Write-Host "The key already exists, nothing was changed: $store"; exit 1 }

function Read-Plain([string]$Prompt) {
  $secure = Read-Host $Prompt -AsSecureString
  (New-Object System.Net.NetworkCredential('', $secure)).Password
}

Write-Host ''
Write-Host 'Choose a password: at least 8 characters, English letters, numbers or symbols.'
Write-Host 'Write it down somewhere safe. Without it the app can not be updated.'
$password = Read-Plain 'Password'
if ($password -cnotmatch '^[\x21-\x7E]{8,}$') { Write-Host 'Too short, or has spaces / non-English letters. Run again.'; exit 1 }
if ((Read-Plain 'Same password again') -cne $password) { Write-Host 'The two passwords are different. Run again.'; exit 1 }

New-Item -ItemType Directory -Force $KeyDir | Out-Null
$env:SICTM_KEY_PASSWORD = $password
try {
  & $Keytool -genkeypair -keystore $store -storetype PKCS12 -alias upload -keyalg RSA -keysize 2048 `
    -validity 10000 -dname 'CN=SICTM, O=SICTM, C=SD' `
    -storepass:env SICTM_KEY_PASSWORD -keypass:env SICTM_KEY_PASSWORD
  if ($LASTEXITCODE -ne 0) { Write-Host 'keytool failed.'; exit 1 }
  $listing = & $Keytool -list -v -keystore $store -alias upload -storepass:env SICTM_KEY_PASSWORD
  $listing | Select-String 'SHA1:|SHA256:' | ForEach-Object { $_.Line.Trim() } | Set-Content -Encoding ascii $fingerprints
} finally {
  Remove-Item Env:\SICTM_KEY_PASSWORD
}

# Backslashes are escape characters in a .properties file.
$escaped = $password.Replace('\', '\\')
$lines = @(
  "storePassword=$escaped",
  "keyPassword=$escaped",
  'keyAlias=upload',
  "storeFile=$($store.Replace('\', '/'))"
)
[System.IO.File]::WriteAllLines($PropertiesPath, $lines, [System.Text.Encoding]::ASCII)

Write-Host ''
Write-Host 'Done. The key is here:'
Write-Host "  $store"
Write-Host 'Copy this file AND the password to a second safe place (USB stick or your own cloud).'
Write-Host 'Never send them to anyone.'
