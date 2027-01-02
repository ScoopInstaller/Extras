param(
    [Parameter(Mandatory)]
    [string] $Dir
)

$appPrefix = [System.IO.Path]::GetFullPath((Split-Path $Dir)).TrimEnd('\') + '\'

function Test-WsmPath {
    param([string] $Path)
    if (-not $Path) { return $false }
    try {
        [System.IO.Path]::GetFullPath($Path.Trim(' "')).StartsWith($appPrefix, [System.StringComparison]::OrdinalIgnoreCase)
    } catch {
        $false
    }
}

function Test-WsmCommand {
    param([string] $Command)
    if (-not $Command) { return $false }
    $Command = $Command.Trim()
    $exe = if ($Command -match '^"([^"]+)"') {
        $Matches[1]
    } elseif ($Command -match '^(.*?\.exe)(?:\s|$)') {
        $Matches[1]
    } else {
        $Command
    }
    Test-WsmPath $exe
}

foreach ($assoc in @(
    @('.dmg', 'WSM.MacDiskImage'),
    @('.pkg', 'WSM.MacPackage'),
    @('.app', 'WSM.MacAppBundle')
)) {
    $ext, $progId = $assoc
    $cmdVal = (Get-ItemProperty -LiteralPath "HKCU:\Software\Classes\$progId\shell\open\command" -ErrorAction SilentlyContinue).'(default)'
    if (Test-WsmCommand $cmdVal) {
        Remove-Item -LiteralPath "HKCU:\Software\Classes\$progId" -Recurse -Force -ErrorAction SilentlyContinue
        $deleteKey = $false
        try {
            $key = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey("Software\Classes\$ext", $true)
            if ($key) {
                try {
                    if ($key.GetValue('') -eq $progId) {
                        if ($key.SubKeyCount -eq 0 -and $key.ValueCount -le 1) {
                            $deleteKey = $true
                        } else {
                            $key.DeleteValue('', $false)
                        }
                    }
                } finally {
                    $key.Dispose()
                }
            }
        } catch {}
        if ($deleteKey) {
            Remove-Item -LiteralPath "HKCU:\Software\Classes\$ext" -Force -ErrorAction SilentlyContinue
        }
    }
}

$runKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
$runVal = (Get-ItemProperty -LiteralPath $runKey -Name 'WSM' -ErrorAction SilentlyContinue).WSM
if (Test-WsmCommand $runVal) {
    Remove-ItemProperty -LiteralPath $runKey -Name 'WSM' -ErrorAction SilentlyContinue
}

$programs = [Environment]::GetFolderPath('Programs')
$desktop = [Environment]::GetFolderPath('Desktop')
$appData = [Environment]::GetFolderPath('ApplicationData')
$wsmApps = if ($programs) { Join-Path $programs 'WSM Apps' }
$pinned = if ($appData) { Join-Path $appData 'Microsoft\Internet Explorer\Quick Launch\User Pinned' }
$dirs = @($programs, $wsmApps, $desktop, $(if ($pinned) { Join-Path $pinned 'TaskBar' }))

$removedWsmApps = $false
$shell = New-Object -ComObject WScript.Shell
try {
    foreach ($folder in $dirs) {
        if ($folder -and (Test-Path -LiteralPath $folder)) {
            Get-ChildItem -LiteralPath $folder -Filter '*.lnk' -File -ErrorAction SilentlyContinue | ForEach-Object {
                try {
                    if (Test-WsmPath $shell.CreateShortcut($_.FullName).TargetPath) {
                        Remove-Item -LiteralPath $_.FullName -Force -ErrorAction SilentlyContinue
                        if ($folder -eq $wsmApps) {
                            $removedWsmApps = $true
                        }
                    }
                } catch {}
            }
        }
    }

    $implicit = if ($pinned) { Join-Path $pinned 'ImplicitAppShortcuts' }
    if ($implicit -and (Test-Path -LiteralPath $implicit)) {
        Get-ChildItem -LiteralPath $implicit -Filter '*.lnk' -File -Recurse -ErrorAction SilentlyContinue | ForEach-Object {
            try {
                if (Test-WsmPath $shell.CreateShortcut($_.FullName).TargetPath) {
                    $parent = $_.DirectoryName
                    Remove-Item -LiteralPath $_.FullName -Force -ErrorAction SilentlyContinue
                    if ($parent -ne $implicit -and -not (Get-ChildItem -LiteralPath $parent -Force -ErrorAction SilentlyContinue)) {
                        Remove-Item -LiteralPath $parent -Force -ErrorAction SilentlyContinue
                    }
                }
            } catch {}
        }
    }

    if ($removedWsmApps -and (Test-Path -LiteralPath $wsmApps) -and -not (Get-ChildItem -LiteralPath $wsmApps -Force -ErrorAction SilentlyContinue)) {
        Remove-Item -LiteralPath $wsmApps -Force -ErrorAction SilentlyContinue
    }
} finally {
    [void][System.Runtime.InteropServices.Marshal]::ReleaseComObject($shell)
}
