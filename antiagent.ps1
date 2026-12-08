#Requires -Version 5.1
[CmdletBinding(SupportsShouldProcess, ConfirmImpact='Medium')]
param(
    [ValidateSet('Doctor','Install','Launch','Revert','CurrentProfile','Session')]
    [string]$Action = 'Doctor',
    [ValidateSet('Edge','Chrome','Firefox','Brave')]
    [string]$Browser = 'Edge',
    [switch]$SoftwareRendering,
    [ValidatePattern('^(Default|Profile [1-9][0-9]*)$')]
    [string]$ProfileDirectory
)
Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT) {
    throw 'Windows is required. For Safari on macOS, see the README.'
}
$Browser = @('Edge','Chrome','Firefox','Brave') | Where-Object { $_ -eq $Browser }
if ($SoftwareRendering -and ($Browser -eq 'Firefox' -or $Action -notin @('Install','Launch'))) {
    throw '-SoftwareRendering is available for Install or Launch on Edge, Chrome and Brave only.'
}
if ($env:SESSIONNAME -eq 'Services' -and $Action -in @('Launch','Session')) {
    throw 'Launch or Session must run in an interactive user session.'
}

if ($Action -ne 'Session' -and $PSBoundParameters.ContainsKey('ProfileDirectory')) {
    throw '-ProfileDirectory is only for Session.'
}
if ($Action -eq 'Session' -and (-not $ProfileDirectory -or $Browser -eq 'Firefox')) {
    throw 'Session requires an explicit existing -ProfileDirectory on Edge, Chrome or Brave. Use CurrentProfile for Firefox.'
}

if ($Action -eq 'CurrentProfile') {
    $settings = @{ Edge = 'edge://settings/system'; Chrome = 'chrome://settings/system'; Brave = 'brave://settings/system'; Firefox = 'about:preferences#general' }[$Browser]
    $extensions = @{ Edge = 'edge://extensions'; Chrome = 'chrome://extensions'; Brave = 'brave://extensions'; Firefox = 'about:addons' }[$Browser]
    [pscustomobject][ordered]@{
        Browser = $Browser
        ExtensionsAddress = $extensions
        InThisWindow = 'Paste ExtensionsAddress in the intended window. If an ordinary, non-security extension is suspected, temporarily disable only that extension, retry once, then restore it. Do not turn off security or managed extensions.'
        SettingsAddress = $settings
        KeepForFutureSessions = if ($Browser -eq 'Firefox') {
            'Under Performance, turn off recommended settings to expose the hardware acceleration toggle. Record the original values, turn off acceleration and restart normally. Restore the original values and restart to revert.'
        } else {
            'In SettingsAddress, record the original graphics acceleration setting. Turn it off and relaunch normally once. The browser saves the preference across restarts and it may affect multiple profiles. Restore the original setting and relaunch to revert.'
        }
        Limit = 'Read-only guidance. No hot patch. Graphics changes may not help crashes unrelated to the GPU. If managed, ask the administrator; do not override the policy.'
    }
    return
}

function Get-SafeDirectory([string]$Path) {
    $full = [IO.Path]::GetFullPath($Path)
    if ($full -notmatch '^[A-Za-z]:\\' -or $full -match '["\x00-\x1f]') {
        throw 'A local drive path without control characters is required.'
    }
    $current = $full
    while ($current) {
        $item = Get-Item -LiteralPath $current -Force -ErrorAction SilentlyContinue
        if ($item -and (-not $item.PSIsContainer -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint))) {
            throw "Refusing non-directory or reparse point: $current"
        }
        $current = Split-Path -LiteralPath $current
    }
    return $full
}

function Get-ExecutableCandidates([string]$Name) {
    $relative = @{
        Edge = 'Microsoft\Edge\Application\msedge.exe'
        Chrome = 'Google\Chrome\Application\chrome.exe'
        Firefox = 'Mozilla Firefox\firefox.exe'
        Brave = 'BraveSoftware\Brave-Browser\Application\brave.exe'
    }[$Name]
    $roots = @([Environment]::GetFolderPath('ProgramFiles'), [Environment]::GetFolderPath('ProgramFilesX86'),
        [Environment]::GetFolderPath('LocalApplicationData'))
    foreach ($base in ($roots | Where-Object { $_ } | Select-Object -Unique)) {
        Join-Path $base $relative
    }
}

function Get-LaunchArguments([string]$Name, [string]$Profile, [bool]$Software) {
    if ($Name -eq 'Firefox') { return ('-no-remote -profile "{0}" about:blank' -f $Profile) }
    $parts = @('--user-data-dir="{0}"' -f $Profile)
    if ($Software) { $parts += '--disable-gpu' }
    $parts += 'about:blank'
    return ($parts -join ' ')
}

function Get-SafeLink([string]$Path) {
    $item = Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
    if ($item -and ($item.PSIsContainer -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint))) {
        throw "Refusing non-file or reparse point: $Path"
    }
    return $item
}

function Test-OwnedShortcut($Link, [string[]]$Targets, [string[]]$AllowedArgs, [string]$Marker) {
    return ($Link.Description -ceq $Marker -and $Link.TargetPath -in $Targets -and
        $Link.Arguments -cin $AllowedArgs -and $Link.WorkingDirectory -eq (Split-Path -LiteralPath $Link.TargetPath))
}

function Ensure-Directory([string]$Path) {
    [void](Get-SafeDirectory $Path)
    [void][IO.Directory]::CreateDirectory($Path)
    [void](Get-SafeDirectory $Path)
}

$local = [Environment]::GetFolderPath('LocalApplicationData')
if (-not $local) { throw 'LocalAppData could not be resolved.' }
$candidates = @(Get-ExecutableCandidates $Browser)
$exe = $null
foreach ($candidate in $candidates) {
    $item = Get-Item -LiteralPath $candidate -ErrorAction SilentlyContinue
    if ($item -and -not $item.PSIsContainer -and -not ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        $exe = $item
        break
    }
}


if ($Action -eq 'Session') {
    if (-not $exe) { throw "$Browser not found in standard install locations." }
    $config = @{
        Edge = @('Microsoft\Edge\User Data','Microsoft\Edge','msedge')
        Chrome = @('Google\Chrome\User Data','Google\Chrome','chrome')
        Brave = @('BraveSoftware\Brave-Browser\User Data','BraveSoftware\Brave','brave')
    }[$Browser]
    foreach ($hive in 'HKCU','HKLM') {
        $policyPath = "$($hive):\SOFTWARE\Policies\$($config[1])"
        $policy = Get-ItemProperty -LiteralPath $policyPath -Name UserDataDir -ErrorAction SilentlyContinue
        if ($policy) { throw 'A managed UserDataDir is configured. Session refuses to select a profile in this case.' }
    }
    if ($env:CHROME_USER_DATA_DIR) { throw 'A custom CHROME_USER_DATA_DIR is set. Session supports only the default browser data location.' }
    $existingRoot = Get-SafeDirectory (Join-Path $local $config[0])
    $existingProfile = Get-SafeDirectory (Join-Path $existingRoot $ProfileDirectory)
    $prefs = Get-Item -LiteralPath (Join-Path $existingProfile 'Preferences') -Force -ErrorAction SilentlyContinue
    if (-not $prefs -or $prefs.PSIsContainer -or ($prefs.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw 'Existing profile not verified. In the intended browser window, open its version page and copy the last component of Profile Path (e.g. Default or Profile 2). No profile was created.'
    }
    if (Get-Process -Name $config[2] -ErrorAction SilentlyContinue) {
        throw "$Browser is still running. Save work and use the browser's Exit menu. Retry when it has closed; this tool never stops a process."
    }
    if ($PSCmdlet.ShouldProcess("$Browser / $ProfileDirectory", 'Open existing profile once with graphics acceleration disabled')) {
        $sessionFlags = '--user-data-dir="{0}" --profile-directory="{1}" --disable-gpu' -f $existingRoot, $ProfileDirectory
        Start-Process -FilePath $exe.FullName -WorkingDirectory $exe.DirectoryName -ArgumentList $sessionFlags
    }
    return
}

$base = Get-SafeDirectory (Join-Path $local 'AntiAgentWorkerCrash-v1')
$profiles = Get-SafeDirectory (Join-Path $base 'profiles')
$key = $Browser.ToLowerInvariant()
$standardProfile = Join-Path $profiles $key
$gpuProfile = Join-Path $profiles "$key-software"
$profile = if ($SoftwareRendering) { $gpuProfile } else { $standardProfile }
$launchers = Get-SafeDirectory (Join-Path $base 'launchers')
$linkPath = Join-Path $launchers "AntiAgentWorkerCrash - $Browser.lnk"
$marker = "AntiAgentWorkerCrash/v1/$Browser/6AB2D1C4"

if ($Action -eq 'Doctor') {
    [pscustomobject][ordered]@{
        Browser = $Browser
        Installed = [bool]$exe
        Version = if ($exe) { $exe.VersionInfo.ProductVersion } else { $null }
        Executable = if ($exe) { $exe.FullName } else { $null }
        Launcher = if (Get-SafeLink $linkPath) { $linkPath } else { $null }
        IsolatedProfile = $standardProfile
        AlternateProfile = if ($Browser -ne 'Firefox') { $gpuProfile } else { $null }
        Health = 'Detection only; no crash diagnosis or security certification.'
    }
    return
}

$flags = Get-LaunchArguments $Browser $profile ([bool]$SoftwareRendering)
$allowed = @(Get-LaunchArguments $Browser $standardProfile $false)
if ($Browser -ne 'Firefox') { $allowed += Get-LaunchArguments $Browser $gpuProfile $true }

if ($Action -eq 'Revert') {
    if (-not (Get-SafeLink $linkPath)) { Write-Output 'No launcher to revert. Profiles were kept.'; return }
    $shell = New-Object -ComObject WScript.Shell
    $shortcut = $shell.CreateShortcut($linkPath)
    if (-not (Test-OwnedShortcut $shortcut $candidates $allowed $marker)) {
        throw "The existing shortcut does not match the managed launcher; left untouched: $linkPath"
    }
    if ($PSCmdlet.ShouldProcess($linkPath, 'Remove managed launcher (keep all profile data)')) {
        Remove-Item -LiteralPath $linkPath -ErrorAction Stop
        Write-Output 'Managed launcher removed. Isolated profiles and running browsers were kept.'
    }
    return
}

if (-not $exe) { throw "$Browser not found in standard install locations. Install it from its vendor and run Doctor." }

if ($Action -eq 'Launch') {
    if ($PSCmdlet.ShouldProcess($Browser, 'Open isolated browser window')) {
        Ensure-Directory $profile
        Start-Process -FilePath $exe.FullName -WorkingDirectory $exe.DirectoryName -ArgumentList $flags
    }
    return
}

if (-not $PSCmdlet.ShouldProcess($linkPath, 'Install isolated browser launcher')) { return }
Ensure-Directory $launchers
$existing = Get-SafeLink $linkPath
$shell = New-Object -ComObject WScript.Shell
if ($existing) {
    $shortcut = $shell.CreateShortcut($linkPath)
    if (-not (Test-OwnedShortcut $shortcut $candidates $allowed $marker)) {
        throw "Existing shortcut is not managed; left untouched: $linkPath"
    }
    if ($shortcut.TargetPath -ne $exe.FullName -or $shortcut.Arguments -cne $flags) {
        throw 'A managed launcher with other settings exists. Revert it first, then reinstall.'
    }
    Ensure-Directory $profile
    Write-Output "Already installed: $linkPath"
    return
}
Ensure-Directory $profile
$pending = Join-Path $launchers ("pending-{0}.lnk" -f [Guid]::NewGuid().ToString('N'))
try {
    $shortcut = $shell.CreateShortcut($pending)
    $shortcut.TargetPath = $exe.FullName
    $shortcut.Arguments = $flags
    $shortcut.WorkingDirectory = $exe.DirectoryName
    $shortcut.Description = $marker
    $shortcut.Save()
    $written = $shell.CreateShortcut($pending)
    if (-not (Test-OwnedShortcut $written $candidates @($flags) $marker)) {
        throw 'The shell did not round-trip the expected shortcut properties.'
    }
    [IO.File]::Move($pending, $linkPath)
} finally {
    if (Get-SafeLink $pending) { Remove-Item -LiteralPath $pending -ErrorAction Stop }
}
Write-Output "Installed: $linkPath"