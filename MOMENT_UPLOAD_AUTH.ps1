$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Security

function Get-AppDirectory {
    $root = Join-Path $env:LOCALAPPDATA 'MOMENT Studio'
    if (!(Test-Path -LiteralPath $root -PathType Container)) {
        throw "MOMENT Studio was not found under $root"
    }

    $candidates = @(Get-ChildItem -LiteralPath $root -Directory -Filter 'app-*' | Where-Object {
        ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) -eq 0 -and
        (Test-Path -LiteralPath (Join-Path $_.FullName 'MOMENT_Studio_Supabase.py')) -and
        (Test-Path -LiteralPath (Join-Path $_.FullName 'pythonw.exe')) -and
        (Test-Path -LiteralPath (Join-Path $_.FullName 'start.py'))
    })

    if ($candidates.Count -eq 0) {
        throw 'No complete MOMENT Studio app-* installation was found.'
    }
    if ($candidates.Count -eq 1) {
        return $candidates[0].FullName
    }

    Write-Host 'Choose the MOMENT Studio installation to configure:'
    for ($i = 0; $i -lt $candidates.Count; $i++) {
        Write-Host "$($i + 1). $($candidates[$i].FullName)"
    }
    $selection = Read-Host 'Installation number'
    if ($selection -notmatch '^\d+$') {
        throw 'Invalid installation selection.'
    }
    $index = [int]$selection - 1
    if ($index -lt 0 -or $index -ge $candidates.Count) {
        throw 'Invalid installation selection.'
    }
    return $candidates[$index].FullName
}

function Read-UploadKey([string]$path) {
    if (!(Test-Path -LiteralPath $path -PathType Leaf)) {
        throw 'No upload key is configured for this installation.'
    }

    $encrypted = [IO.File]::ReadAllBytes($path)
    $plain = [Security.Cryptography.ProtectedData]::Unprotect(
        $encrypted,
        $null,
        [Security.Cryptography.DataProtectionScope]::CurrentUser
    )
    try {
        $key = [Text.Encoding]::ASCII.GetString($plain)
        if ($key -cnotmatch '^[0-9A-Fa-f]{64}$') {
            throw 'The protected upload key has an invalid format.'
        }
        return $true
    }
    finally {
        [Array]::Clear($plain, 0, $plain.Length)
    }
}

function Set-UploadKey([string]$path) {
    if (Test-Path -LiteralPath $path -PathType Leaf) {
        $replace = Read-Host 'A key is already configured. Replace it? (y/N)'
        if ($replace -notmatch '^(y|yes)$') {
            Write-Host 'No changes made.'
            return
        }
    }

    $secureKey = Read-Host 'Enter the 64-character MOMENT_UPLOAD_KEY' -AsSecureString
    $pointer = [IntPtr]::Zero
    $plain = $null
    $encrypted = $null
    $temporaryPath = "$path.$([Guid]::NewGuid().ToString('N')).tmp"
    try {
        $pointer = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secureKey)
        $key = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($pointer)
        if ($key -cnotmatch '^[0-9A-Fa-f]{64}$') {
            throw 'The upload key must be exactly 64 hexadecimal characters.'
        }

        $plain = [Text.Encoding]::ASCII.GetBytes($key)
        $encrypted = [Security.Cryptography.ProtectedData]::Protect(
            $plain,
            $null,
            [Security.Cryptography.DataProtectionScope]::CurrentUser
        )
        [IO.File]::WriteAllBytes($temporaryPath, $encrypted)
        Move-Item -LiteralPath $temporaryPath -Destination $path -Force
    }
    finally {
        if ($pointer -ne [IntPtr]::Zero) {
            [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($pointer)
        }
        if ($plain) {
            [Array]::Clear($plain, 0, $plain.Length)
        }
        if ($encrypted) {
            [Array]::Clear($encrypted, 0, $encrypted.Length)
        }
        if (Test-Path -LiteralPath $temporaryPath) {
            Remove-Item -LiteralPath $temporaryPath -Force
        }
        if ($secureKey) {
            $secureKey.Dispose()
        }
    }
}

$appDirectory = Get-AppDirectory
$keyPath = Join-Path $appDirectory 'moment.dat'
Write-Host "Selected installation: $appDirectory"
Write-Host 'The key is protected for the current Windows user and is never displayed.'
Write-Host '1. Configure or replace the upload key'
Write-Host '2. Verify the saved key can be decrypted by this Windows user'
$action = Read-Host 'Choose 1 or 2'

if ($action -eq '1') {
    Set-UploadKey $keyPath
}
elseif ($action -ne '2') {
    throw 'Choose 1 or 2.'
}

$null = Read-UploadKey $keyPath
Write-Host 'Verification passed: this Windows user can decrypt the saved upload key.'
Write-Host 'This local check does not contact or validate the upload service.'
