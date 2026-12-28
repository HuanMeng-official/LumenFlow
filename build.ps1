# LumenFlow build script -- Windows / Android
#
# Usage:  .\build.ps1
#
# Injects the app version (from pubspec.yaml) and build date via --dart-define
# so runtime code does not need to bundle pubspec.yaml or guess build dates.

$ErrorActionPreference = 'Stop'

$buildDate = Get-Date -Format 'yyyy-MM-dd'
$versionLine = Get-Content -Path 'pubspec.yaml' | Where-Object { $_ -match '^\s*version:\s*(.+)$' } | Select-Object -First 1
if (-not $versionLine) {
    throw 'Error: failed to read version from pubspec.yaml'
}
$appVersion = (($versionLine -replace '^\s*version:\s*', '').Trim() -split '\+')[0].Trim()
if ([string]::IsNullOrWhiteSpace($appVersion)) {
    throw 'Error: parsed empty app version from pubspec.yaml'
}

$choices = [System.Management.Automation.Host.ChoiceDescription[]]@(
    [System.Management.Automation.Host.ChoiceDescription]::new('&Windows'),
    [System.Management.Automation.Host.ChoiceDescription]::new('&Android')
)

$selected = $Host.UI.PromptForChoice(
    'Build Target',
    'Select the platform to build:',
    $choices,
    0
)

switch ($selected) {
    0 {
        Write-Output "Building Windows (release), APP_VERSION=$appVersion, BUILD_DATE=$buildDate"
        flutter build windows --release --dart-define=APP_VERSION=$appVersion --dart-define=BUILD_DATE=$buildDate
    }
    1 {
        Write-Output "Building Android universal APK (release), APP_VERSION=$appVersion, BUILD_DATE=$buildDate"
        flutter build apk --release --dart-define=APP_VERSION=$appVersion --dart-define=BUILD_DATE=$buildDate
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
        Move-Item `
            'build/app/outputs/flutter-apk/app-release.apk' `
            'build/app/outputs/flutter-apk/app-universal-release.apk' `
            -Force
        Move-Item `
            'build/app/outputs/flutter-apk/app-release.apk.sha1' `
            'build/app/outputs/flutter-apk/app-universal-release.apk.sha1' `
            -Force

        Write-Output "Building Android split APKs (release), APP_VERSION=$appVersion, BUILD_DATE=$buildDate"
        flutter build apk --release --split-per-abi --dart-define=APP_VERSION=$appVersion --dart-define=BUILD_DATE=$buildDate
    }
}

exit $LASTEXITCODE
