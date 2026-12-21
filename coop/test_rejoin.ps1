# Local two-runner regression: drop a client, rejoin a live floor, then drop the host.
param(
    [ValidateRange(0, 500)][int]$LagMs = 80,
    [ValidateRange(0, 30)][int]$LossPct = 5,
    [ValidateRange(15,60)][int]$HostFPS = 60,
    [ValidateRange(15,60)][int]$ClientFPS = 60,
    [switch]$Jitter,
    [ValidateRange(1024, 65535)][int]$Port = 27526,
    [switch]$CombatOnly,
    [switch]$FinishDrop,
    [switch]$PauseDrop,
    [switch]$ScriptRetry,
    [switch]$DialogueOnly,
    [switch]$PhoneOnly,
    [switch]$VanOnly,
    [switch]$SpectatorOnly,
    [switch]$ReturnOnly,
    [switch]$TransitOnly,
    [switch]$JonesOnly,
    [switch]$MansionOnly,
    [switch]$Campaign,
    [int[]]$Chapters = @(),
    [switch]$Races,
    [switch]$Stress,
    [switch]$Encounters,
    [switch]$JacketLoss,
    [switch]$Scenario,
    [int]$HostLevel = 121, [int]$TestAuto = 1, [string]$TestTarget = '', [int]$DurationSec = 22
)
$ErrorActionPreference = 'Stop'
$work = (Resolve-Path (Join-Path $PSScriptRoot '..\_work')).Path
$exe = 'Hotline Miami Super R-R.exe'
$save = Join-Path $env:APPDATA 'Hotline_Miami_Super_R-R'
if (Get-Process -Name ([IO.Path]::GetFileNameWithoutExtension($exe)) -ErrorAction SilentlyContinue) {
    throw 'Close the game first. The runner shares its save folder.'
}
if (!(Test-Path -LiteralPath "$save\skip")) { throw 'This test needs an existing profile with the splash screens skipped.' }
Add-Type -AssemblyName System.Windows.Forms
if (!('TestWindows' -as [type])) {
    if ($PSVersionTable.PSEdition -eq 'Core') {
        Add-Type -Path "$PSScriptRoot\TestWindows.cs"
    } else {
        Add-Type -Path "$PSScriptRoot\TestWindows.cs" -ReferencedAssemblies System.Drawing
    }
}
$display = [Windows.Forms.Screen]::AllScreens | Where-Object { !$_.Primary } | Select-Object -First 1
if (!$display) { throw 'No secondary monitor available. No game launched.' }
$area = $display.WorkingArea
$width = [Math]::Min(864, [int]([Math]::Floor($area.Width / 2) - 12))
$height = [Math]::Min($area.Height - 16, [int]($width * 9 / 16) + 32)
$windows = @{}
$verified = @{}
Write-Host "Quiet test on $($display.DeviceName) $area"
$run = Join-Path $work ('rejoin-' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
New-Item -ItemType Directory -Path $run | Out-Null
Write-Host "Test logs: $run"
$root = Split-Path $work -Parent
$cli = "$root\_tools\utmt_cli\UndertaleModCli.exe"
$flag = $env:SUPERRR_QUIET_TEST
try {
    $env:SUPERRR_QUIET_TEST = '1'
    & cmd /c "`"$cli`" load `"$root\_backup_original\data.win`" -s `"$PSScriptRoot\patch\ApplyCoop.csx`" -o `"$run\data.win`" -f < NUL" *> "$run\patch.log"
    if ($LASTEXITCODE -or !(Select-String -Path "$run\patch.log" -Pattern 'Quiet test: windowed startup and silent master gain')) {
        Get-Content "$run\patch.log" -Tail 16
        throw 'Quiet patch failed, refusing to start a fullscreen or audible runner.'
    }
} finally {
    $env:SUPERRR_QUIET_TEST = $flag
}
if (Get-Process -Name ([IO.Path]::GetFileNameWithoutExtension($exe)) -ErrorAction SilentlyContinue) {
    throw 'The game started during patching. Test cancelled before touching the profile.'
}
$profiles = Join-Path $run 'profile'
Copy-Item -LiteralPath $save -Destination $profiles -Recurse -Force
$copies = [Collections.Generic.List[string]]::new()
$copies.Add("$run\data.win")

function Update-TestWindows {
    foreach ($entry in $windows.Values) {
        if ([TestWindows]::Check($entry.Process, $entry.Slot)) {
            if (!$verified[$entry.Process.Id]) {
                Write-Host "PASS background window $($entry.Name) $($entry.Slot)"
                $verified[$entry.Process.Id] = $true
            }
        } elseif (!$entry.Process.HasExited -and [DateTime]::UtcNow -gt $entry.Deadline) {
            throw "Could not keep $($entry.Name) in the background on the secondary display. $([TestWindows]::Describe($entry.Process))"
        }
    }
}

function Start-TestRunner([string]$name, [string]$role, [int]$level = 121, [int]$scenario = 11) {
    $dir = Join-Path $run $name
    New-Item -ItemType Directory -Path $dir | Out-Null
    $binaries = @(Get-ChildItem "$work\game" -File | Where-Object Extension -in '.dll','.exe')
    foreach ($binary in $binaries + (Get-Item "$run\data.win")) {
        $copy = Copy-Item -LiteralPath $binary.FullName -Destination $dir -PassThru
        $copies.Add($copy.FullName)
    }
    $music = Get-Item "$work\game\Music"
    $target = $music.FullName
    if ($music.LinkType -eq 'Junction') { $target = @($music.Target)[0] }
    New-Item -ItemType Junction -Path "$dir\Music" -Target $target | Out-Null
    $idSetting = ''
    if ($name -eq 'Second') {
        $idSetting = Get-Content "$run\First\coop.ini" | Where-Object { $_ -match '^player_id=.+' }
        if (!$idSetting) { throw 'First client did not persist its player_id' }
    }
    Set-Content "$dir\coop.ini" -Encoding ASCII -Value @"
[coop]
ip=127.0.0.1
port=$Port
name=$name
$idSetting
windowed=0
auto=$role
test_level=$level
test_auto=$scenario
test_target=$TestTarget
qa_command=0
qa_cap=$(if ($role -eq 'host') { $HostFPS } else { $ClientFPS })
qa_jitter=$([int]$Jitter.IsPresent)
netsim_lag=$LagMs
netsim_loss=$LossPct
"@
    $left = $area.Left + 6
    if ($role -eq 'join') { $left += [int][Math]::Floor($area.Width / 2) }
    $slot = [Drawing.Rectangle]::new($left, $area.Top + 8, $width, $height)
    $p = [TestWindows]::Launch("$dir\$exe", $dir, $slot)
    $windows[$p.Id] = @{ Process=$p; Slot=$slot; Name=$name; Deadline=[DateTime]::UtcNow.AddSeconds(12) }
    return $p
}

function Stop-TestRunner($runner) {
    if ($runner) { $windows.Remove($runner.Id) }
    if ($runner -and !$runner.HasExited) {
        $runner.Kill()
        $runner.WaitForExit()
    }
}

function Wait-TestLog($runner, [string]$name, [string]$pattern, [int]$count = 1) {
    $log = "$run\$name\coop_log.txt"
    $until = [DateTime]::UtcNow.AddSeconds(50)
    do {
        Update-TestWindows
        if ($runner.HasExited) { throw "$name exited before $pattern" }
        if ($verified[$runner.Id] -and (Test-Path $log) -and @(Select-String -Path $log -Pattern $pattern).Count -ge $count) {
            Write-Host "PASS $name $pattern"
            return
        }
        Start-Sleep -Milliseconds 80
    } while ([DateTime]::UtcNow -lt $until)
    Get-Content $log -Tail 10
    Write-Host ([TestWindows]::Describe($runner))
    throw "Timeout: $name $pattern"
}

$server = $client = $null
try {
    if ($Campaign -or $Races -or $Encounters -or $Stress -or $PauseDrop -or $ScriptRetry) {
        . "$PSScriptRoot\tests\Campaign.ps1"
        Invoke-CampaignChecks
        return
    }
    if ($MansionOnly) {
        $TestTarget = 'Panther'
        $server = Start-TestRunner Host host 135 9
        Wait-TestLog $server Host 'hosting on UDP port'
        $client = Start-TestRunner First join 135 9
        Wait-TestLog $client First 'ready for snapshot in rmMansionMainHall'
        Wait-TestLog $client First 'test: client stands next to sprPanther'
        Wait-TestLog $server Host 'host: objPanther killed the partner'
        Wait-TestLog $client First 'client: killed in melee'
        Wait-TestLog $server Host 'partner died in rmMansionMainHall'
        Wait-TestLog $server Host 'floor restart .* in rmMansionMainHall'
        Wait-TestLog $client First 'floor restart .* in rmMansionMainHall'
        Wait-TestLog $server Host 'client ready: snapshot in rmMansionMainHall' 2
        Wait-TestLog $client First 'ready for snapshot in rmMansionMainHall' 2
        return
    }
    if ($JonesOnly) {
        $server = Start-TestRunner Host host 101 18
        Wait-TestLog $server Host 'hosting on UDP port'
        $client = Start-TestRunner First join 101 18
        Wait-TestLog $client First 'ready for snapshot in rmSecretSewer'
        Wait-TestLog $server Host 'test: Jones conversation'
        Wait-TestLog $client First 'test: Jones conversation'
        Wait-TestLog $server Host 'test: Jones active and input unlocked'
        Wait-TestLog $client First 'test: Jones active and input unlocked'
        return
    }
    if ($TransitOnly) {
        $upstairs = @{141='rmPhoneHomUpstairsBiker';106='rmPhoneHomUpstairs';145='rmGriffinUpstairs'}[$HostLevel]
        if (!$upstairs) { throw 'Use -HostLevel 141, 106 or 145 for this test.' }
        $server = Start-TestRunner Host host $HostLevel 17
        Wait-TestLog $server Host 'hosting on UDP port'
        $client = Start-TestRunner First join $HostLevel 17
        Wait-TestLog $client First 'test: stepping on the floor exit'
        Wait-TestLog $server Host 'host: leaving .* for room'
        Wait-TestLog $client First "ready for snapshot in $upstairs "
        Wait-TestLog $server Host 'test: single mobile player and visible partner'
        Wait-TestLog $client First 'test: single mobile player and visible partner'
        return
    }
    if ($ReturnOnly) {
        $server = Start-TestRunner Host host 96 16
        Wait-TestLog $server Host 'hosting on UDP port'
        $client = Start-TestRunner First join 96 16
        Wait-TestLog $client First 'ready for snapshot in rmHouse1Upstairs'
        Wait-TestLog $server Host 'test: host return encounter'
        Wait-TestLog $client First 'test: client return encounter'
        Stop-TestRunner $client
        Wait-TestLog $server Host 'state 3 -> 1 in rmHouse1Downstairs'
        $client = Start-TestRunner Second join 96 16
        Wait-TestLog $client Second 'test: client return encounter'
        Wait-TestLog $server Host 'client ready: snapshot in rmHouse1Downstairs' 3
        return
    }
    if ($SpectatorOnly) {
        $server = Start-TestRunner Host host 121 15
        Wait-TestLog $server Host 'hosting on UDP port'
        $client = Start-TestRunner First join 121 15
        Wait-TestLog $server Host 'partner died in rmOfficeEntrance'
        Stop-TestRunner $client
        Wait-TestLog $server Host 'state 3 -> 1 in rmOfficeEntrance'
        $client = Start-TestRunner Second join 121 15
        Wait-TestLog $client Second 'resume: restored spectator'
        Wait-TestLog $client Second 'beat rmOfficeEntrance active=1 .*players=0 dead=1 puppets=1'
        Wait-TestLog $server Host 'partner died in rmOfficeEntrance' 2
        Stop-TestRunner $client
        Wait-TestLog $server Host 'state 3 -> 1 in rmOfficeEntrance' 2
        $client = Start-TestRunner Guest join 121 15
        Wait-TestLog $client Guest 'test: new player has control'
        Wait-TestLog $client Guest 'beat rmOfficeEntrance active=1 .*players=1 dead=0 puppets=1'
        if (Select-String "$run\Guest\coop_log.txt" -Pattern 'resume: restored') { throw 'Guest inherited a checkpoint' }
        Write-Host 'PASS separate guest spawn'
        return
    }
    if ($VanOnly) {
        $server = Start-TestRunner Host host 121 14
        Wait-TestLog $server Host 'hosting on UDP port'
        $client = Start-TestRunner First join 121 14
        Wait-TestLog $server Host 'test: van on active floor, clear reset'
        Wait-TestLog $client First 'test: van on active floor, clear reset'
        Wait-TestLog $server Host 'test: host spawned reinforcement'
        Wait-TestLog $client First 'test: reinforcements without local AI'
        Wait-TestLog $server Host 'test: bottle landed at'
        Wait-TestLog $client First 'test: bottle landed at'
        foreach ($marker in 'test: van stopped at','test: bottle landed at') {
            $points = foreach ($name in 'Host','First') {
                ((Select-String -Path "$run\$name\coop_log.txt" -Pattern $marker)[0].Line -split $marker)[1]
            }
            if (!$points[0] -or $points[0] -ne $points[1]) { throw "$marker mismatch $points" }
            Write-Host "PASS $marker $($points[0])"
        }
        return
    }
    if ($PhoneOnly) {
        $server = Start-TestRunner Host host 106 13
        Wait-TestLog $server Host 'hosting on UDP port'
        $client = Start-TestRunner First join 106 13
        Wait-TestLog $client First 'ready for snapshot in rmBuildingFloor4'
        Wait-TestLog $client First 'test: no early client call'
        Wait-TestLog $client First 'test: client answers real phone'
        Wait-TestLog $server Host 'test: real call synced'
        Wait-TestLog $client First 'test: real call synced'
        Wait-TestLog $server Host 'test: back in control after real call'
        Wait-TestLog $client First 'test: back in control after real call'
        $lines = foreach ($name in 'Host','First') {
            ((Select-String -Path "$run\$name\coop_log.txt" -Pattern 'test: real call synced' -Encoding UTF8)[0].Line -split 'real call synced ')[1]
        }
        if ($lines[0] -cne $lines[1]) { throw 'Phone dialogue text mismatch' }
        Write-Host 'PASS matching original dialogue text'
        return
    }
    if ($DialogueOnly) {
        $server = Start-TestRunner Host host 121 12
        Wait-TestLog $server Host 'hosting on UDP port'
        $client = Start-TestRunner First join 121 12
        Wait-TestLog $server Host 'test: cleared floor and opened conversation'
        Wait-TestLog $client First 'test: received floor completion'
        Wait-TestLog $client First 'test: both lines and portrait drawn, client input blocked'
        Stop-TestRunner $client
        Wait-TestLog $server Host 'state 3 -> 1 in rmOfficeEntrance'
        $client = Start-TestRunner Second join 121 12
        Wait-TestLog $client Second 'test: received floor completion'
        Wait-TestLog $client Second 'test: both lines and portrait drawn, client input blocked'
        $ini = "$run\Host\coop.ini"
        $initial = Get-Content $ini -Raw
        Set-Content $ini -Encoding ASCII -Value ($initial + "`r`ntest_stage=advance")
        Wait-TestLog $client Second 'test: host advanced dialogue'
        Set-Content $ini -Encoding ASCII -Value ($initial + "`r`ntest_stage=replace")
        Wait-TestLog $client Second 'test: portrait and text refreshed on same line'
        Set-Content $ini -Encoding ASCII -Value ($initial + "`r`ntest_stage=close")
        Wait-TestLog $client Second 'test: conversation closed on cleared floor'
        return
    }
    if ($Scenario) {
        $server = Start-TestRunner Host host $HostLevel $TestAuto
        Wait-TestLog $server Host 'hosting on UDP port'
        $client = Start-TestRunner Client join $HostLevel $TestAuto
        $until = [DateTime]::UtcNow.AddSeconds($DurationSec)
        while ([DateTime]::UtcNow -lt $until) {
            Update-TestWindows
            if ($client.HasExited -or $server.HasExited) { throw 'Test runner exited early' }
            Start-Sleep -Milliseconds 80
        }
        foreach ($name in 'Host','Client') { Get-Content "$run\$name\coop_log.txt" -Tail 35 }
        return
    }
    if ($FinishDrop) {
        $server = Start-TestRunner Host host 121 3
        Wait-TestLog $server Host 'hosting on UDP port'
        $client = Start-TestRunner First join 121 3
        Wait-TestLog $server Host 'host: partner finished knocked-out'
        Stop-TestRunner $client
        Wait-TestLog $server Host 'restored interrupted finish'
        $client = Start-TestRunner Second join 121 3
        Wait-TestLog $client Second 'resume: restored'
        Wait-TestLog $client Second 'beat rmOfficeEntrance active=1 .*knocked=1'
        if ((Get-Content "$run\Host\coop_log.txt" -Raw) -match 'test: host received CORPSE') { throw 'Duplicate corpse after interrupted finish' }
        return
    }
    if ($CombatOnly) {
        $server = Start-TestRunner Host host 121 3
        Wait-TestLog $server Host 'hosting on UDP port'
        $client = Start-TestRunner First join 121 3
        Wait-TestLog $client First 'test: client received host projectile objBullet'
        Wait-TestLog $server Host 'test: host removed picked weapon'
        Wait-TestLog $server Host 'host: partner finished knocked-out'
        Wait-TestLog $server Host 'test: host received CORPSE'
        Wait-TestLog $server Host 'test: host received THROW'
        return
    }
    $server = Start-TestRunner Host host
    Wait-TestLog $server Host 'hosting on UDP port'
    $client = Start-TestRunner First join
    Wait-TestLog $client First 'test: reconnect markers verified'
    Wait-TestLog $server Host 'test: stored pistol 5 at'
    Stop-TestRunner $client
    Wait-TestLog $server Host 'state 3 -> 1 in rmOfficeEntrance'
    $client = Start-TestRunner Second join
    Wait-TestLog $client Second 'test: reconnect markers verified'
    Wait-TestLog $client Second 'resume: restored sprPWalk9mm ammo 5 at'
    $stored = ((Select-String -Path "$run\Host\coop_log.txt" -Pattern 'test: stored pistol 5 at')[0].Line -split ' at ')[1]
    $restored = ((Select-String -Path "$run\Second\coop_log.txt" -Pattern 'resume: restored sprPWalk9mm ammo 5 at')[0].Line -split ' at ')[1]
    if (!$stored -or $stored -ne $restored) { throw "Player position changed $stored -> $restored" }
    Write-Host "PASS matching player position $stored"
    Wait-TestLog $client Second 'beat rmOfficeEntrance active=1 .*puppets=1 ghosts=[1-9]'
    $log = Get-Content "$run\Host\coop_log.txt" -Raw
    $afterDrop = ($log -split 'state 3 -> 1 in rmOfficeEntrance')[-1]
    if ($afterDrop -match 'room start |entering level |test: placed reconnect markers' -or
        $afterDrop -notmatch 'client ready: snapshot in rmOfficeEntrance') {
        throw 'Host reloaded the floor or did not send a new snapshot'
    }
    Stop-TestRunner $server
    Wait-TestLog $client Second 'connection ended on client floor: back to menu'
    Wait-TestLog $client Second 'room start rmMenu state 4 role 2'
    Wait-TestLog $client Second 'state -1 -> 4 in rmMenu'
    $server = Start-TestRunner Replacement host 96 4
    Wait-TestLog $server Replacement 'hosting on UDP port'
    Add-Content "$run\Second\coop.ini" -Encoding ASCII -Value 'test_rejoin=1'
    Wait-TestLog $client Second 'test: pressing F8 after connection loss'
    Wait-TestLog $client Second 'ready for snapshot in rmHouse1Downstairs'
    Wait-TestLog $server Replacement 'client ready: snapshot in rmHouse1Downstairs'
    Wait-TestLog $server Replacement 'host: REQ_EXIT denied'
    Wait-TestLog $server Replacement 'host: leaving rmHouse1Downstairs for room 97'
    Wait-TestLog $server Replacement 'client ready: snapshot in rmHouse1Upstairs'
    Wait-TestLog $client Second 'test: upstairs loadout sprPWalk9mm ammo 7'
    Wait-TestLog $client Second 'beat rmHouse1Upstairs active=1 .*puppets=1 ghosts=[1-9]'
    Wait-TestLog $client Second 'restart blocked: partner still alive'
    Wait-TestLog $server Replacement 'floor restart .* in rmHouse1Upstairs'
    Wait-TestLog $client Second 'floor restart .* in rmHouse1Upstairs'
    Wait-TestLog $server Replacement 'client ready: snapshot in rmHouse1Upstairs' 2
    $epochs = @(Select-String -Path "$run\Replacement\coop_log.txt" -Pattern 'snapshot in rmHouse1Upstairs epoch (\d+)' |
        ForEach-Object { $_.Matches[0].Groups[1].Value } | Select-Object -Unique)
    if ($epochs.Count -lt 2) { throw 'Restart did not produce a new floor generation' }
    foreach ($pair in @(@($server,'Replacement'), @($client,'Second'))) {
        $runner, $name = $pair
        $until = [DateTime]::UtcNow.AddSeconds(15)
        do {
            Update-TestWindows
            $log = Get-Content "$run\$name\coop_log.txt" -Raw
            $afterRestart = ($log -split 'room start rmHouse1Upstairs')[-1]
            if ($runner.HasExited -or $afterRestart -match 'partner died in rmHouse1Upstairs') {
                throw "$name failed to restore the living partner"
            }
            if ($afterRestart -match 'beat rmHouse1Upstairs active=1 .*players=1 dead=0 puppets=1') { break }
            if ([DateTime]::UtcNow -gt $until) { throw "$name has no live player after restart" }
            Start-Sleep -Milliseconds 250
        } while ($true)
        Write-Host "PASS $name live partner after restart"
    }
} finally {
    Stop-TestRunner $client
    Stop-TestRunner $server
    [TestWindows]::Close()
    Get-ChildItem $profiles -File -Force | Copy-Item -Destination $save -Force
    foreach ($f in Get-ChildItem $profiles -File -Force) {
        if ((Get-FileHash $f.FullName).Hash -ne (Get-FileHash (Join-Path $save $f.Name)).Hash) {
            throw "Profile restore failed for $($f.Name)"
        }
    }
    Write-Host 'Original profile files restored and verified.'
    # Keep logs and configs, never traverse the Music junction.
    foreach ($file in $copies) {
        if ($file.StartsWith("$run\", [StringComparison]::OrdinalIgnoreCase) -and (Test-Path -LiteralPath $file)) {
            Remove-Item -LiteralPath $file -Force
        }
    }
}
