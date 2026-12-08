#Requires -Version 5.1
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2.0

function Assert-True([bool]$Value, [string]$Message) {
    if (-not $Value) { throw $Message }
    Write-Output "PASS $Message"
}
function Assert-Fails([scriptblock]$Block, [string]$Pattern) {
    try { & $Block | Out-Null } catch {
        Assert-True ($_.Exception.Message -match $Pattern) "Refuses $Pattern"
        return
    }
    throw "Expected a failure: $Pattern"
}

$scriptPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'antiagent.ps1'
$source = [IO.File]::ReadAllText($scriptPath)
$lexemes = $null
$parseErrors = $null
[void][System.Management.Automation.Language.Parser]::ParseFile($scriptPath, [ref]$lexemes, [ref]$parseErrors)
Assert-True ($parseErrors.Count -eq 0) 'PowerShell source parses'
Assert-True ($source -notmatch '(?i)PasswordLeakDetection|PasswordManagerEnabled|--no-sandbox|--disable-web-security|remote-debugging|Stop-Process|Register-ScheduledTask|Invoke-WebRequest|ExecutionPolicy\s+Bypass') 'No policy override, security flags or background installer'
foreach ($browser in 'Edge','Chrome','Firefox','Brave') {
    $result = & $scriptPath -Action Doctor -Browser $browser
    Assert-True ($result.Browser -eq $browser -and $result.IsolatedProfile -like "*AntiAgentWorkerCrash-v1*") "$browser Doctor matches and returns a dedicated profile"
}
Assert-Fails { & $scriptPath -Action Install -Browser Firefox -SoftwareRendering -WhatIf } 'available.*only'

# Execute the same code against a temporary root and a harmless existing target, without launching it.
$fixture = Join-Path ([IO.Path]::GetTempPath()) ('aawc-tests-' + [Guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($fixture)
$env:AAWC_Fixture = $fixture
$localLine = '$local = [Environment]::GetFolderPath(''LocalApplicationData'')'
$targetLine = '$candidates = @(Get-ExecutableCandidates $Browser)'
Assert-True ($source.Contains($localLine) -and $source.Contains($targetLine)) 'Fixture substitutions match exact source'
$fixturePath = Join-Path $fixture 'antiagent.ps1'
$fixtureSource = $source.Replace($localLine, '$local = $env:AAWC_Fixture').Replace($targetLine, '$candidates = @((Join-Path $env:WINDIR ''System32\notepad.exe''))')
[IO.File]::WriteAllText($fixturePath,$fixtureSource)
try {
    $root = Join-Path $fixture 'AntiAgentWorkerCrash-v1'
    & $fixturePath -Action Install -Browser Edge -WhatIf | Out-Null
    Assert-True (-not (Test-Path -LiteralPath $root)) 'Install WhatIf does not create any app directory'
    foreach ($browser in 'Edge','Chrome','Firefox','Brave') {
        & $fixturePath -Action Install -Browser $browser | Out-Null
        $info = & $fixturePath -Action Doctor -Browser $browser
        $shell = New-Object -ComObject WScript.Shell
        $shortcut = $shell.CreateShortcut($info.Launcher)
        $argPattern = if ($browser -eq 'Firefox') {'^-no-remote -profile "'} else {'^--user-data-dir="'}
        Assert-True ($shortcut.Arguments -match $argPattern -and $shortcut.Arguments.Contains($info.IsolatedProfile)) "$browser shortcut isolates the browser profile"
        $hash = (Get-FileHash -LiteralPath $info.Launcher).Hash
        & $fixturePath -Action Install -Browser $browser.ToLowerInvariant() | Out-Null
        Assert-True ($hash -eq (Get-FileHash -LiteralPath $info.Launcher).Hash) "$browser second install is idempotent"
        & $fixturePath -Action Revert -Browser $browser -WhatIf | Out-Null
        Assert-True (Test-Path -LiteralPath $info.Launcher) "$browser revert WhatIf does not delete"
        & $fixturePath -Action Revert -Browser $browser | Out-Null
        Assert-True ((-not (Test-Path -LiteralPath $info.Launcher)) -and (Test-Path -LiteralPath $info.IsolatedProfile)) "$browser revert removes only the owned launcher"
        & $fixturePath -Action Revert -Browser $browser | Out-Null
    }
    & $fixturePath -Action Install -Browser Chrome -SoftwareRendering | Out-Null
    $chrome = & $fixturePath -Action Doctor -Browser Chrome
    $link = $shell.CreateShortcut($chrome.Launcher)
    Assert-True ($link.Arguments.Contains('--disable-gpu') -and $link.Arguments.Contains($chrome.AlternateProfile)) 'GPU variant is opt-in and uses a different profile'
    Assert-Fails { & $fixturePath -Action Install -Browser Chrome } 'other settings'
    $link.Description = 'An unrelated shortcut'
    $link.Save()
    Assert-Fails { & $fixturePath -Action Revert -Browser Chrome } 'does not match'
    Assert-True (Test-Path -LiteralPath $chrome.Launcher) 'Revert preserves a modified or unrelated shortcut'
    Assert-Fails { & $fixturePath -Action Install -Browser Chrome } 'not managed'
} finally {
    $resolved = (Resolve-Path -LiteralPath $fixture).Path
    $expectedBase = [IO.Path]::GetTempPath().TrimEnd('\') + '\aawc-tests-'
    if ($resolved.StartsWith($expectedBase, [StringComparison]::OrdinalIgnoreCase)) {
        Remove-Item -LiteralPath $resolved -Recurse -Force
    }
    Remove-Item Env:\AAWC_Fixture
}
