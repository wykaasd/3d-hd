# Godot 4.8 console. Import once before running this suite.
[CmdletBinding()]
param(
    [string]$Engine = $env:GODOT_BIN,
    [switch]$Graphics,
    [string]$OutputDirectory = "",
    [string]$Position = ""
)

$ErrorActionPreference = "Stop"
$project = Split-Path -Parent $PSScriptRoot
if (-not $Engine) {
    $Engine = "godot"
    if ($env:LOCALAPPDATA) {
        $preferred = Join-Path $env:LOCALAPPDATA "Programs/Godot/Godot_v4.8-stable_win64_console.exe"
        if (Test-Path -LiteralPath $preferred) { $Engine = $preferred }
    }
}
if (-not $OutputDirectory) {
    $OutputDirectory = Join-Path ([System.IO.Path]::GetTempPath()) ("tangmen-" + [guid]::NewGuid().ToString("N"))
}
$folder = (New-Item -ItemType Directory -Force -Path $OutputDirectory).FullName
$before = $env:TANG_TEST_DIR
$priorEncoding = [Console]::OutputEncoding

function Invoke-WorldCheck {
    param([string]$Name, [string[]]$Options, [string]$Expected)
    $log = Join-Path $folder "$Name.log"
    $env:TANG_TEST_DIR = (New-Item -ItemType Directory -Force -Path (Join-Path $folder $Name)).FullName
    Write-Output "Running $Name"
    # Check the transcript too. A script exception can leave the engine exit code at 0.
    $ErrorActionPreference = "Continue"
    & $Engine --path $project --audio-driver Dummy @Options *> $log
    $result = $LASTEXITCODE
    $ErrorActionPreference = "Stop"
    $lines = Get-Content -LiteralPath $log
    if ($result -ne 0 -or ($lines -match 'ERROR:|SCRIPT ERROR|SHADER ERROR') -or -not ($lines -match $Expected)) {
        $lines | Select-Object -Last 25
        throw "$Name failed. See $log"
    }
    $lines | Select-Object -Last 1
}

try {
    [Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
    Invoke-WorldCheck "actors" @("--headless","--script","res://art/test_actors.gd") "ACTORS faces=80 FAIL=0"
    Invoke-WorldCheck "journeys" @("--headless","--script","res://world/test_journeys.gd") "JOURNEYS routes=30 thresholds=20 .* FAIL=0"
    Invoke-WorldCheck "navigation" @("--headless","--script","res://world/test.gd") "map 6 cumulative paths .* errors 0"
    Invoke-WorldCheck "physics" @("--headless","--script","res://world/test_physics.gd") "SUMMARY .* errors=0"
    Invoke-WorldCheck "clearance" @("--headless","--script","res://world/test_clearance.gd") "CLEARANCE meshes=\d+ samples=\d+ FAIL=0"
    Invoke-WorldCheck "paint" @("--headless","--script","res://world/test_tiles.gd") "PAINT plates=5 sprays=3 FAIL=0"
    Invoke-WorldCheck "texels" @("--headless","--script","res://world/texel_audit.gd") "px/m FAIL=0"
    if ($Graphics) {
        $window = @("--resolution","1280x720")
        if ($Position) { $window += @("--position",$Position) }
        Invoke-WorldCheck "texels-gpu" ($window + @("--script","res://world/texel_audit.gd")) "px/m FAIL=0"
        Invoke-WorldCheck "lighting" ($window + @("--script","res://world/test_lighting.gd")) "LIGHTING checks=\d+ FAIL=0"
        Invoke-WorldCheck "sprites" ($window + @("--script","res://world/test_actor_views.gd")) "VALLEY CAST .* FAIL=0"
        Invoke-WorldCheck "views" ($window + @("--script","res://world/test_views.gd")) "VIEWS 88 .* MARKERS 176 FAIL 0"
        Invoke-WorldCheck "roads-ui" ($window + @("--script","res://world/test_roads_ui.gd")) "ROADS UI checks=\d+ FAIL=0"
        Invoke-WorldCheck "walk" ($window + @("--fixed-fps","30","--script","res://world/render_realm.gd","--","--walk","--inspect")) "WALK frames=266 .* FAIL=0"
        Invoke-WorldCheck "controls" ($window + @("--","--verify","--buttons")) 'INPUT \d+ errors \[\]'
    }
    Write-Output "World checks passed. Logs and captures in $folder"
} finally {
    $env:TANG_TEST_DIR = $before
    [Console]::OutputEncoding = $priorEncoding
}
