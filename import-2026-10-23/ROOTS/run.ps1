param(
    [ValidateSet('preview', 'android', 'doctor', 'check', 'test', 'build-web')]
    [string]$Target = 'preview',
    [string]$DeviceId
)

$ErrorActionPreference = 'Stop'
$projectRoot = $PSScriptRoot
$flutterCommand = Join-Path $projectRoot '.tooling\flutter\bin\flutter.bat'
if (-not (Test-Path -LiteralPath $flutterCommand)) {
    $configuredFlutter = if ($env:FLUTTER_ROOT) { Join-Path $env:FLUTTER_ROOT 'bin\flutter.bat' } else { $null }
    $pathFlutter = Get-Command flutter.bat,flutter -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($configuredFlutter -and (Test-Path -LiteralPath $configuredFlutter)) {
        $flutterCommand = $configuredFlutter
    }
    elseif ($pathFlutter) {
        $flutterCommand = $pathFlutter.Source
    }
    else {
        throw 'Flutter SDK not found. Read HANDOFF.md. Use .tooling/flutter, FLUTTER_ROOT, or Flutter on PATH.'
    }
}
$env:PUB_CACHE = Join-Path $projectRoot '.tooling\pub-cache'
Push-Location -LiteralPath $projectRoot
try {
    switch ($Target) {
        'preview' { & $flutterCommand --no-version-check run -d web-server --web-hostname 127.0.0.1 --web-port 5173 }
        'android' {
            if (-not $DeviceId) {
                $connectedDevices = & $flutterCommand --no-version-check devices --machine | ConvertFrom-Json
                $androidDevices = @($connectedDevices | Where-Object { $_.targetPlatform -like 'android-*' })
                if ($androidDevices.Count -ne 1) {
                    throw 'Connect one Android phone/emulator, or select one with: .\run.ps1 android -DeviceId DEVICE_ID'
                }
                $DeviceId = $androidDevices[0].id
            }
            & $flutterCommand --no-version-check run -d $DeviceId
        }
        'doctor' { & $flutterCommand --no-version-check doctor }
        'check' { & $flutterCommand --no-version-check analyze }
        'test' { & $flutterCommand --no-version-check test }
        'build-web' { & $flutterCommand --no-version-check build web --release }
    }
    $runExitCode = $LASTEXITCODE
}
finally {
    Pop-Location
}
exit $runExitCode
