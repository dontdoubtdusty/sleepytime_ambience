# Builds the two shareable zips in release\ through the shared release kit (GitHub\claude\kit\release\make-release.ps1):
#   Drowse-<version>-win-x64.zip          the full app: first install, everything inside.
#   Drowse-<version>-update-win-x64.zip   the app without the sound files; the in-app updater downloads this one, so an update stays small.
# Add -WithSounds when a sound file changed, so the update zip carries the sounds too.
# Add -Upload -Notes "what changed" to publish them as GitHub release v<version> (only when the owner asks).
# Both are self-contained (no .NET install needed), trimmed and compressed to keep the download small.
# Run from anywhere: powershell -ExecutionPolicy Bypass -File tools\make-release.ps1 (or double-click "Make Release.bat").
param([switch]$WithSounds, [switch]$Upload, [string]$Notes = '')
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$kit = Join-Path $root '..\claude\kit\release\make-release.ps1'
if (-not (Test-Path $kit)) { throw "The release kit is missing: $kit" }

# InvariantGlobalization drops the culture data, which the app does not use.
& $kit -Project $root -Name 'Drowse' -VersionFile 'Program.cs' -VersionPattern 'const string Version = "([^"]+)"' `
    -PublishArgs @('--self-contained', 'true', '-p:PublishSingleFile=true', '-p:PublishTrimmed=true', '-p:TrimMode=partial',
                   '-p:EnableCompressionInSingleFile=true', '-p:InvariantGlobalization=true', '-p:DebugType=None') `
    -LeanExclude @('*.mp3', '*.ogg', '*.wav') -Full:$WithSounds -Upload:$Upload -Notes $Notes
