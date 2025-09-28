# update_languages_windows.ps1
$reportPath = "$PSScriptRoot\languages_report_windows.json"

function Get-Version { param($cmd,$args) try { & $cmd $args 2>&1 -join " " } catch { $null } }

$languages = @(
    @{ Name="Python"; Cmd="python"; Args="--version"; UpdateCmd="winget upgrade Python.Python.3"; InstallCmd="winget install Python.Python.3" },
    @{ Name="Node.js"; Cmd="node"; Args="--version"; UpdateCmd="winget upgrade OpenJS.NodeJS"; InstallCmd="winget install OpenJS.NodeJS" },
    @{ Name="Java"; Cmd="java"; Args="-version"; UpdateCmd="winget upgrade EclipseAdoptium.Temurin.17.JDK"; InstallCmd="winget install EclipseAdoptium.Temurin.17.JDK" },
    @{ Name="Go"; Cmd="go"; Args="version"; UpdateCmd="winget upgrade GoLang.Go"; InstallCmd="winget install GoLang.Go" },
    @{ Name="PHP"; Cmd="php"; Args="-version"; UpdateCmd="winget upgrade PHP.PHP"; InstallCmd="winget install PHP.PHP" },
    @{ Name="Ruby"; Cmd="ruby"; Args="-v"; UpdateCmd="winget upgrade RubyInstallerTeam.Ruby"; InstallCmd="winget install RubyInstallerTeam.Ruby" },
    @{ Name=".NET SDK"; Cmd="dotnet"; Args="--version"; UpdateCmd="winget upgrade Microsoft.DotNet.SDK.8"; InstallCmd="winget install Microsoft.DotNet.SDK.8" }
)

$before = @(); $added = @()
foreach ($lang in $languages) {
    if (Get-Command $lang.Cmd -ErrorAction SilentlyContinue) {
        $before += @{ Name=$lang.Name; Version=Get-Version $lang.Cmd $lang.Args; Status="Installed" }
    } else {
        $before += @{ Name=$lang.Name; Version=$null; Status="Not Installed" }
    }
}

foreach ($lang in $languages) {
    if (Get-Command $lang.Cmd -ErrorAction SilentlyContinue) {
        if ((Read-Host "Atualizar $($lang.Name)? (S/N)") -match '^[Ss]$') { Invoke-Expression $lang.UpdateCmd }
    } else {
        if ((Read-Host "Instalar $($lang.Name)? (S/N)") -match '^[Ss]$') { Invoke-Expression $lang.InstallCmd; $added += $lang.Name }
    }
}

$after = @()
foreach ($lang in $languages) {
    if (Get-Command $lang.Cmd -ErrorAction SilentlyContinue) {
        $after += @{ Name=$lang.Name; Version=Get-Version $lang.Cmd $lang.Args; Status="Installed" }
    } else {
        $after += @{ Name=$lang.Name; Version=$null; Status="Not Installed" }
    }
}

$report = @{ Before=$before; After=$after; Added=$added; Timestamp=(Get-Date).ToString("yyyy-MM-dd HH:mm:ss") }
$report | ConvertTo-Json -Depth 3 | Set-Content -Path $reportPath -Encoding UTF8
Write-Host "Relatório salvo em $reportPath"