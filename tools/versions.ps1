param(
    [ValidateSet("new","classic","main")][string]$Build,
    [switch]$PrepareOnly
)
$ErrorActionPreference = "Stop"
$root = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot "..")).Path
$store = Join-Path $env:LOCALAPPDATA "QingxiVersions"
$history = @{
    classic = "8d8e832672548d6d2220505ba09e3ea8a87e1647"
    main = "a0938581ba334d7fbea3d151ae4a383be13c4b73"
}
if (!$Build) {
    Write-Host ""
    Write-Host "    青溪初晓    /    选择试玩版本" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "    1    新建模     全员三维、唐门山城与 F5 画质设置"
    Write-Host "    2    原版       换模前的清河镇与田园生活"
    Write-Host "    3    早期版     当时的主线与溪桥奇遇"
    Write-Host ""
    Write-Host "    三版分别存档。关闭游戏后再次打开此菜单即可换版。"
    do { $pick = Read-Host "    请选择 1、2 或 3，输入 0 退出" } until ($pick -in @("0","1","2","3"))
    if ($pick -eq "0") { exit 0 }
    $Build = @("","new","classic","main")[[int]$pick]
}
$paths = @($env:GODOT_BIN, (Join-Path $root ".godot\bin\Godot_v4.8-stable_win64.exe"),
    (Join-Path $env:LOCALAPPDATA "Programs\Godot\Godot_v4.8-stable_win64.exe"))
$paths += @(Get-Command -Name "Godot_v4.8-stable_win64.exe","godot4.exe","godot.exe" -CommandType Application -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source)
$engine = $paths | Where-Object { $_ -and (Test-Path -LiteralPath $_ -PathType Leaf) } | Select-Object -First 1
if (!$engine) { throw "未找到 Godot 4.8。请将 GODOT_BIN 设为 Godot 编辑器的完整路径。" }
$project = $root
if ($history.ContainsKey($Build)) {
    $revision = $history[$Build]
    $project = Join-Path $store "sources\$revision"
    if (!(Test-Path -LiteralPath (Join-Path $project "project.godot"))) {
        Write-Host "正在从本地 Git 提取历史版本，工作分支会保持原样。"
        & git -C $root cat-file -e "$revision^{commit}"
        if ($LASTEXITCODE) { throw "缺少历史提交。请使用完整克隆，在工程目录运行 git fetch origin --tags 后重试。" }
        $null = New-Item -Path (Join-Path $store "sources") -ItemType Directory -Force
        $staging = Join-Path $store ("sources\" + [guid]::NewGuid().ToString("N"))
        $archive = $staging + ".zip"
        try {
            & git -C $root archive --format=zip -0 -o $archive $revision -- . ':(exclude)blender' ':(exclude)screenshots' ':(exclude)docs'
            if ($LASTEXITCODE) { throw "无法导出旧版工程。" }
            Add-Type -AssemblyName System.IO.Compression.FileSystem
            [System.IO.Compression.ZipFile]::ExtractToDirectory($archive,$staging)
            if (!(Test-Path -LiteralPath (Join-Path $staging "project.godot"))) { throw "历史工程文件不完整。" }
            [System.IO.Directory]::Move($staging,$project)
        } finally {
            if (Test-Path -LiteralPath $archive -PathType Leaf) { Remove-Item -LiteralPath $archive }
        }
    }
}
# Scope saves to this child process. The editor import cache belongs to its
# project, so checking one version cannot replace the other version's models.
$env:APPDATA = (New-Item -ItemType Directory -Force -Path (Join-Path $store "profiles\$Build")).FullName
Write-Host "正在检查游戏资源，第一次启动需要等待导入完成。"
$job = Start-Process -FilePath $engine -ArgumentList "--headless","--path",".","--import" -WorkingDirectory $project -WindowStyle Hidden -Wait -PassThru
if ($job.ExitCode -ne 0) { throw "导入失败，退出码 $($job.ExitCode)" }
if ($PrepareOnly) {
    Write-Output $project
    exit 0
}
Start-Process -FilePath $engine -ArgumentList "--path","." -WorkingDirectory $project -WindowStyle Normal
