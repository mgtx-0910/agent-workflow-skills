#requires -Version 7.0
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string] $EditorPath,

    [Parameter(Mandatory)]
    [string] $WorkspacePath,

    [Parameter(Mandatory)]
    [ValidatePattern('\A-{1,2}[a-zA-Z][a-zA-Z0-9-]*\z')]
    [string] $NewWindowFlag
)

$ErrorActionPreference = 'Stop'

if (-not $IsWindows) { throw '此启动脚本仅支持 Windows。' }
if ($NewWindowFlag -in '--user-data-dir', '--profile', '--extensions-dir') {
    throw '必须使用编辑器的新窗口参数，不能切换用户配置。'
}
if (-not [IO.Path]::IsPathFullyQualified($EditorPath) -or
    -not [IO.Path]::IsPathFullyQualified($WorkspacePath)) {
    throw '请传入已核实的编辑器和工作区绝对路径。'
}

$editor = Get-Item -LiteralPath $EditorPath
$workspace = Get-Item -LiteralPath $WorkspacePath
if ($editor -isnot [IO.FileInfo] -or $workspace -isnot [IO.FileInfo]) {
    throw '编辑器和工作区必须是文件。'
}

$start = [Diagnostics.ProcessStartInfo]::new()
$start.UseShellExecute = $false
$start.WorkingDirectory = $workspace.DirectoryName
switch ($editor.Extension) {
    '.exe' {
        $start.FileName = $editor.FullName
        $start.ArgumentList.Add($NewWindowFlag)
        $start.ArgumentList.Add($workspace.FullName)
    }
    { $_ -in '.cmd', '.bat' } {
        # 批处理需经 cmd 解析。拒绝可能被 shell 或批处理展开的路径字符。
        foreach ($path in $editor.FullName, $workspace.FullName) {
            if ($path -match '["%!\r\n]') {
                throw '此路径无法安全地通过批处理启动器传递，请使用已验证的替代工作区打开方式。'
            }
        }
        $start.FileName = Join-Path ([Environment]::SystemDirectory) 'cmd.exe'
        $start.Arguments = '/d /v:off /s /c ""{0}" {1} "{2}""' -f $editor.FullName, $NewWindowFlag, $workspace.FullName
    }
    default { throw '需要已核实的 .exe、.cmd 或 .bat 启动入口。' }
}

foreach ($key in @($start.Environment.Keys)) {
    if ($key -match '\AGIT_CONFIG_(COUNT|(?:KEY|VALUE)_[0-9]+)\z') {
        [void] $start.Environment.Remove($key)
    }
}

# 这里得到的是启动器 PID，不一定是处理工作区的最终编辑器进程。
$child = [Diagnostics.Process]::Start($start)
try {
    [pscustomobject]@{ LauncherPid = $child.Id; Workspace = $workspace.FullName }
} finally {
    $child.Dispose()
}
