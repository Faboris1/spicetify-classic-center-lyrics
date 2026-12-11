<#
.SYNOPSIS
    One-click installer, updater, and uninstaller for Classic Center Lyrics (Spicetify).
.EXAMPLE
    iwr -useb https://raw.githubusercontent.com/Faboris1/spicetify-classic-center-lyrics/main/scripts/install.ps1 | iex
.EXAMPLE
    .\scripts\install.ps1 -Local
.EXAMPLE
    .\scripts\install.ps1 -Uninstall
#>
[CmdletBinding()]
param(
    [switch]$Uninstall,
    [switch]$Reapply,
    [switch]$Local,
    [switch]$NoPause
)

$ErrorActionPreference = "Stop"

$RepoOwner = "Faboris1"
$RepoName = "spicetify-classic-center-lyrics"
$RepoRawBase = "https://raw.githubusercontent.com/$RepoOwner/$RepoName/main"
$ExtensionFile = "classicCenterLyrics.js"

function Write-Banner {
    Write-Host ""
    Write-Host "  ====================================================" -ForegroundColor DarkGreen
    Write-Host "    Spotify Classic Center Lyrics  |  Spicetify Setup" -ForegroundColor Green
    Write-Host "    by Doni Moore (@Faboris1)" -ForegroundColor DarkGray
    Write-Host "  ====================================================" -ForegroundColor DarkGreen
    Write-Host ""
}

function Write-Step {
    param([string]$Step, [string]$Message)
    Write-Host "  [$Step] " -ForegroundColor Green -NoNewline
    Write-Host $Message -ForegroundColor White
}

function Write-Ok {
    param([string]$Message)
    Write-Host "  [OK]  " -ForegroundColor Green -NoNewline
    Write-Host $Message -ForegroundColor Gray
}

function Write-WarnLine {
    param([string]$Message)
    Write-Host "  [!]   " -ForegroundColor Yellow -NoNewline
    Write-Host $Message -ForegroundColor Yellow
}

function Write-ErrLine {
    param([string]$Message)
    Write-Host "  [ERR] " -ForegroundColor Red -NoNewline
    Write-Host $Message -ForegroundColor Red
}

function Resolve-SpicetifyExe {
    $cmd = Get-Command spicetify -ErrorAction SilentlyContinue
    if ($cmd -and (Test-Path $cmd.Source)) {
        return $cmd.Source
    }

    $candidates = @(
        (Join-Path $env:LOCALAPPDATA "spicetify\spicetify.exe"),
        (Join-Path $env:APPDATA "spicetify\spicetify.exe"),
        (Join-Path $env:USERPROFILE ".spicetify\spicetify.exe")
    )

    foreach ($candidate in $candidates) {
        if ($candidate -and (Test-Path $candidate)) {
            return $candidate
        }
    }

    return $null
}

function Test-SpotifyInstallation {
    $desktopExe = Join-Path $env:APPDATA "Spotify\Spotify.exe"
    if (Test-Path $desktopExe) {
        $ver = (Get-Item $desktopExe).VersionInfo.ProductVersion
        Write-Ok "Desktop Spotify detected (version $ver)"
        return $true
    }

    $msStoreApp = try {
        Get-AppxPackage -Name "*SpotifyAB.SpotifyMusic*" -ErrorAction SilentlyContinue
    } catch {
        $null
    }
    if ($msStoreApp) {
        Write-WarnLine "Microsoft Store version of Spotify detected."
        Write-WarnLine "Spicetify only supports the standard desktop installer from https://www.spotify.com/download/windows/"
        return $false
    }

    Write-WarnLine "Spotify was not found at '$desktopExe'."
    Write-WarnLine "Install standard desktop Spotify first if Spicetify cannot locate it."
    return $true
}

function Initialize-Spicetify {
    $exe = Resolve-SpicetifyExe
    if ($exe) {
        $ver = (& $exe -v 2>$null)
        Write-Ok "Spicetify CLI found (v$ver)"
        return $exe
    }

    Write-WarnLine "Spicetify CLI is not installed."
    $answer = Read-Host "  Install official Spicetify CLI now? [Y/n]"
    if ($answer -and $answer.Trim().ToLowerInvariant() -notin @("y", "yes", ([string][char]0x0434), ([string][char]0x0434 + [char]0x0430))) {
        throw "Spicetify CLI is required. Aborted by user."
    }

    Write-Step "CLI" "Installing official Spicetify CLI..."
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $tempInstaller = Join-Path $env:TEMP ("spicetify-cli-install-{0}.ps1" -f [guid]::NewGuid().ToString("N"))
    try {
        Invoke-WebRequest -UseBasicParsing -Uri "https://raw.githubusercontent.com/spicetify/cli/main/install.ps1" -OutFile $tempInstaller
        & powershell -NoProfile -ExecutionPolicy Bypass -File $tempInstaller
        if ($LASTEXITCODE -ne 0) {
            throw "Spicetify CLI installer failed with exit code $LASTEXITCODE."
        }
    } finally {
        if ($tempInstaller -and [System.IO.File]::Exists($tempInstaller)) {
            try {
                [System.IO.File]::Delete($tempInstaller)
            } catch {
                Write-Verbose "Temp installer cleanup skipped: $($_.Exception.Message)"
            }
        }
    }

    $localBin = Join-Path $env:LOCALAPPDATA "spicetify"
    if ((Test-Path $localBin) -and ($env:PATH -notlike "*$localBin*")) {
        $env:PATH = "$localBin;$env:PATH"
    }

    $exe = Resolve-SpicetifyExe
    if (-not $exe) {
        throw "Spicetify CLI installation finished, but spicetify.exe was not found. Restart PowerShell and run again."
    }

    Write-Ok "Spicetify CLI installed."
    return $exe
}

function Get-ExtensionsDir {
    param([string]$SpicetifyExe)

    $userdata = (& $SpicetifyExe path userdata 2>$null | Select-Object -First 1)
    if ($userdata -and $userdata.Trim()) {
        $extDir = Join-Path $userdata.Trim() "Extensions"
    } else {
        $extDir = Join-Path $env:APPDATA "spicetify\Extensions"
    }

    if (-not (Test-Path $extDir)) {
        New-Item -ItemType Directory -Path $extDir -Force | Out-Null
    }
    return $extDir
}

function Invoke-SpicetifyApply {
    param([string]$SpicetifyExe, [switch]$ForceBackup)

    if (-not $ForceBackup) {
        Write-Step "APPLY" "Applying Spicetify changes..."
        & $SpicetifyExe apply
        if ($LASTEXITCODE -eq 0) {
            return
        }
        Write-WarnLine "Direct 'spicetify apply' failed (new Spotify version or missing backup). Running 'spicetify backup apply'..."
    } else {
        Write-Step "APPLY" "Running 'spicetify backup apply'..."
    }

    & $SpicetifyExe backup apply
    if ($LASTEXITCODE -ne 0) {
        throw "spicetify backup apply failed with exit code $LASTEXITCODE. Close Spotify completely and try again."
    }
}

function Install-Extension {
    param([string]$SpicetifyExe, [switch]$UseLocal)

    Write-Step "1/4" "Checking Spotify installation..."
    $desktopOk = Test-SpotifyInstallation
    if (-not $desktopOk) {
        throw "Please replace the Microsoft Store Spotify app with the standard desktop installer from spotify.com."
    }

    Write-Step "2/4" "Resolving Spicetify Extensions directory..."
    $extDir = Get-ExtensionsDir -SpicetifyExe $SpicetifyExe
    $targetPath = Join-Path $extDir $ExtensionFile
    Write-Ok "Extensions folder: $extDir"

    Write-Step "3/4" "Installing $ExtensionFile..."
    $localSource = $null
    if ($UseLocal -and -not [string]::IsNullOrWhiteSpace($PSScriptRoot)) {
        $candidate = Join-Path (Split-Path -Parent $PSScriptRoot) $ExtensionFile
        if (Test-Path $candidate) {
            $localSource = $candidate
        }
    }

    if ($localSource) {
        $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
        $content = [System.IO.File]::ReadAllText($localSource, [System.Text.Encoding]::UTF8)
        [System.IO.File]::WriteAllText($targetPath, $content, $utf8NoBom)
        Write-Ok "Copied local file from $localSource"
    } else {
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        $url = "$RepoRawBase/$ExtensionFile"
        Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $targetPath
        Write-Ok "Downloaded latest release from GitHub"
    }

    Write-Step "4/4" "Registering extension and patching Spotify..."
    & $SpicetifyExe config extensions $ExtensionFile
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to update Spicetify extension configuration."
    }

    Invoke-SpicetifyApply -SpicetifyExe $SpicetifyExe
    Write-Host ""
    Write-Ok "Done! Spotify should reopen automatically (restart it manually if needed)."
    Write-Host "      - Mic button click : classic centered /lyrics view (Canvas stays on right)" -ForegroundColor DarkGray
    Write-Host "      - Shift + End      : Spotify's standard lyrics view" -ForegroundColor DarkGray
    Write-Host "      - Shift + Mic      : Spotify's standard lyrics view" -ForegroundColor DarkGray
    Write-Host ""
}

function Uninstall-Extension {
    param([string]$SpicetifyExe)

    Write-Step "1/3" "Removing $ExtensionFile from Spicetify config..."
    & $SpicetifyExe config extensions "$ExtensionFile-"

    Write-Step "2/3" "Deleting extension file..."
    $extDir = Get-ExtensionsDir -SpicetifyExe $SpicetifyExe
    $targetPath = Join-Path $extDir $ExtensionFile
    if ([System.IO.File]::Exists($targetPath)) {
        [System.IO.File]::Delete($targetPath)
        Write-Ok "Removed $targetPath"
    } else {
        Write-Ok "File already removed."
    }

    Write-Step "3/3" "Re-applying Spicetify configuration..."
    Invoke-SpicetifyApply -SpicetifyExe $SpicetifyExe
    Write-Host ""
    Write-Ok "Classic Center Lyrics has been uninstalled. Default Spotify behavior restored."
    Write-Host ""
}

try {
    Write-Banner
    $spicetifyExe = Initialize-Spicetify

    if ($Uninstall) {
        Uninstall-Extension -SpicetifyExe $spicetifyExe
    } elseif ($Reapply) {
        Invoke-SpicetifyApply -SpicetifyExe $spicetifyExe -ForceBackup
        Write-Ok "Re-applied Spicetify patch successfully."
    } else {
        Write-Host "  Choose an action:" -ForegroundColor White
        Write-Host "    [1] Install / Update Classic Center Lyrics" -ForegroundColor Green
        Write-Host "    [2] Re-apply after Spotify update (spicetify backup apply)" -ForegroundColor Cyan
        Write-Host "    [3] Uninstall (restore default Spotify)" -ForegroundColor Yellow
        Write-Host "    [0] Exit" -ForegroundColor DarkGray
        Write-Host ""

        $choice = Read-Host "  Enter choice [1]"
        if ([string]::IsNullOrWhiteSpace($choice)) { $choice = "1" }

        switch ($choice.Trim()) {
            "1" { Install-Extension -SpicetifyExe $spicetifyExe -UseLocal:$Local }
            "2" {
                Invoke-SpicetifyApply -SpicetifyExe $spicetifyExe -ForceBackup
                Write-Ok "Re-applied Spicetify patch successfully."
            }
            "3" { Uninstall-Extension -SpicetifyExe $spicetifyExe }
            "0" { Write-Host "  Bye!" -ForegroundColor DarkGray }
            default { Write-WarnLine "Unknown option '$choice'. Exiting." }
        }
    }
} catch {
    Write-Host ""
    Write-ErrLine $_.Exception.Message
    Write-Host ""
    exit 1
} finally {
    if (-not $NoPause -and -not $env:CI) {
        # Leave prompt clean when piped through iex; pause only when invoked interactively as a script
        if ($MyInvocation.MyCommand.Path) {
            Write-Host "  Press Enter to close..." -ForegroundColor DarkGray -NoNewline
            [void](Read-Host)
        }
    }
}
