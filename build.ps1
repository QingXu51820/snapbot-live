param(
    [string]$MarvelSnapDir = $env:MARVEL_SNAP_DIR,
    [string]$Configuration = "Release",
    [string]$Output = "dist\SNAP自动对战"
)

$ErrorActionPreference = "Stop"
$Root = $PSScriptRoot

function Find-MarvelSnapDirectory {
    param([string]$Explicit)

    if ($Explicit) {
        $candidate = [System.IO.Path]::GetFullPath($Explicit)
        if ((Split-Path -Leaf $candidate) -ieq "SNAP.exe") {
            $candidate = Split-Path -Parent $candidate
        }
        if (Test-Path -LiteralPath (Join-Path $candidate "SNAP.exe")) {
            return $candidate
        }
        throw "MARVEL SNAP was not found at: $candidate"
    }

    $steamRoots = @()
    $steamKey = "HKCU:\Software\Valve\Steam"
    if (Test-Path $steamKey) {
        $steamPath = (Get-ItemProperty -Path $steamKey -Name SteamPath).SteamPath
        if ($steamPath) {
            $steamRoots += $steamPath
        }
    }
    $steamRoots += @(
        (Join-Path ${env:ProgramFiles(x86)} "Steam"),
        (Join-Path $env:ProgramFiles "Steam")
    ) | Where-Object { $_ }

    $candidates = @()
    foreach ($steam in ($steamRoots | Select-Object -Unique)) {
        $candidates += Join-Path $steam "steamapps\common\MARVEL SNAP"
        $libraries = Join-Path $steam "steamapps\libraryfolders.vdf"
        if (Test-Path -LiteralPath $libraries) {
            foreach ($match in Select-String -LiteralPath $libraries -Pattern '"path"\s+"([^"]+)"') {
                $library = $match.Matches[0].Groups[1].Value.Replace("\\", "\")
                $candidates += Join-Path $library "steamapps\common\MARVEL SNAP"
            }
        }
    }

    foreach ($candidate in ($candidates | Select-Object -Unique)) {
        if (Test-Path -LiteralPath (Join-Path $candidate "SNAP.exe")) {
            return $candidate
        }
    }
    throw "MARVEL SNAP was not found. Set MARVEL_SNAP_DIR or pass -MarvelSnapDir."
}

$MarvelSnapDir = Find-MarvelSnapDirectory -Explicit $MarvelSnapDir
$outputPath = if ([System.IO.Path]::IsPathRooted($Output)) {
    $Output
} else {
    Join-Path $Root $Output
}

Write-Host "MARVEL SNAP: $MarvelSnapDir"
Write-Host "Building bridge..."
dotnet build `
    (Join-Path $Root "src\SnapDirectBridge\SnapDirectBridge.csproj") `
    -c $Configuration `
    "-p:MarvelSnapDir=$MarvelSnapDir"

$bridge = Join-Path $Root "src\SnapDirectBridge\bin\$Configuration\net6.0\SnapDirectBridge.dll"
if (-not (Test-Path -LiteralPath $bridge)) {
    throw "Bridge build did not produce $bridge"
}

Write-Host "Publishing launcher..."
dotnet publish `
    (Join-Path $Root "src\SnapAutoplayLauncher\SnapAutoplayLauncher.csproj") `
    -c $Configuration `
    -r win-x64 `
    --self-contained true `
    -o $outputPath

$bridgeOutput = Join-Path $outputPath "bridge"
New-Item -ItemType Directory -Path $bridgeOutput -Force | Out-Null
Copy-Item -LiteralPath $bridge -Destination (Join-Path $bridgeOutput "SnapDirectBridge.dll") -Force

Write-Host ""
Write-Host "Build complete: $outputPath"
Write-Host "Keep snapbot-research beside this repository, or set SNAPBOT_RESEARCH_ROOT."
