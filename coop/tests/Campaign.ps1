# Invoked from test_rejoin.ps1, with the same private desktop, single pair of runners and profile guard.
function Read-RunLog([string]$name) {
    $file = "$run\$name\coop_log.txt"
    if (Test-Path -LiteralPath $file) {
        $stream = [IO.File]::Open($file,'Open','Read','ReadWrite')
        $reader = [IO.StreamReader]::new($stream)
        try { return $reader.ReadToEnd() } finally { $reader.Dispose() }
    }
    return ''
}
function Send-RunCommand([int]$action,[int]$target,[string]$peer='Host') {
    $script:qaSerial++
    $command = $script:qaSerial * 10000000 + $action * 10000 + $target
    $startMs = [Environment]::TickCount64
    $participants = if ($peer -eq 'Second') { @('Second') } else { @('Host','First') }
    foreach ($side in $participants) {
        if ($peer -eq 'Both' -or $peer -eq $side) {
            $file = "$run\$side\coop.ini"
            if ($action -in 11,12 -and $startMs) {
                if (![TestWindows]::WritePrivateProfileString("coop","qa_start","$startMs",$file)) { throw "Cannot sync $side" }
            }
            if (![TestWindows]::WritePrivateProfileString("coop","qa_command","$command",$file)) {
                throw "Could not send test command to $side"
            }
        }
    }
}
function Wait-RunPair([string]$pattern,[int]$seconds=13,[string]$which='Both') {
    $end = [DateTime]::UtcNow.AddSeconds($seconds)
    do {
        Update-TestWindows
        if ($script:server.HasExited -or $script:client.HasExited) { throw 'Runner closed' }
        $a = (Read-RunLog Host).Substring($script:qaOffsetA)
        $b = (Read-RunLog First).Substring($script:qaOffsetB)
        if (($which -eq 'First' -or $a -match $pattern) -and ($which -eq 'Host' -or $b -match $pattern)) { return $true }
        Start-Sleep -Milliseconds 95
    } while ([DateTime]::UtcNow -lt $end)
    return $false
}
function Set-RunMarker {
    $script:qaOffsetA = (Read-RunLog Host).Length
    $script:qaOffsetB = (Read-RunLog First).Length
}
function Start-RunPair([int]$level) {
    Stop-TestRunner $script:client
    Stop-TestRunner $script:server
    foreach ($side in 'First','Host') {
        $path = "$run\$side"
        if (Test-Path -LiteralPath $path) {
            foreach ($binary in Get-ChildItem -LiteralPath $path -File | Where-Object Extension -in '.dll','.exe','.win') {
                if ($copies.Contains($binary.FullName)) { Remove-Item -LiteralPath $binary.FullName -Force }
            }
            Rename-Item -LiteralPath $path -NewName "$side-$script:qaSerial"
        }
    }
    $script:server = Start-TestRunner Host host 0 19
    Wait-TestLog $script:server Host 'hosting on UDP port'
    $script:client = Start-TestRunner First join 0 19
    Wait-TestLog $script:client First 'WELCOME, slot'
    Set-RunMarker
    Send-RunCommand 1 $level
}
function Invoke-CampaignChecks {
    $script:qaSerial = 0
    if ($ScriptRetry) {
        Start-RunPair 135
        if (!(Wait-RunPair 'QA floor 135 .* count=1 partner=1')) { throw 'No pair in mansion' }
        Set-RunMarker
        Send-RunCommand 2 136
        if (!(Wait-RunPair 'QA floor 136 .* count=1 partner=1')) { throw 'No pair in main hall' }
        Set-RunMarker
        Send-RunCommand 17 0 Host
        if (!(Wait-RunPair 'partner died in rmMansionMainHall' 8 First)) { throw 'Missing host death' }
        Send-RunCommand 18 0 Host
        if (!(Wait-RunPair 'QA spectator stayed down' 8 Host)) { throw 'Missing spectator' }
        if ((Read-RunLog Host) -match 'floor restart') { throw 'Unrequested restart' }
        Set-RunMarker
        Send-RunCommand 18 2 First
        if (!(Wait-RunPair 'floor restart \(survivor retry\)' 6)) { throw 'Missing accepted retry' }
        if (!(Wait-RunPair 'QA floor 136 .* count=1 partner=1' 12)) { throw 'Did not restart together' }
        foreach ($peer in 'Host','First') {
            if ([regex]::Matches((Read-RunLog $peer),'floor restart').Count -ne 1) { throw "Duplicate retry on $peer" }
        }
        Write-Host 'PASS scripted host stays down, survivor requests one shared restart, both alive'
        return
    }
    if ($PauseDrop) {
        $level = if ($Chapters.Count) { $Chapters[0] } else { 139 }
        if ($level -notin 139,145) { throw 'PauseDrop requires chapter 139 or 145' }
        $actor = if ($level -eq 139) { 'objPlayerBiker' } else { 'objPlayerGriffin' }
        Start-RunPair $level
        if (!(Wait-RunPair "QA floor $level .*body=$actor count=1 partner=1")) { throw "No live pair on $level" }
        Send-RunCommand 15 3 Both
        if (!(Wait-RunPair 'QA checkpoint ammo=1' 9 Host)) { throw 'Guest loadout did not reach host' }
        Send-RunCommand 16 1 Both
        if (!(Wait-RunPair 'team paused at frame')) { throw 'No pause before disconnect' }
        Stop-TestRunner $script:client
        Wait-TestLog $script:server Host 'team resumed at frame'
        if ((Read-RunLog Host) -notmatch 'team paused at frame (\d+)[\s\S]*team resumed at frame \1\b') { throw 'Host advanced during pause' }
        $script:client = Start-TestRunner Second join 0 19
        Wait-TestLog $script:client Second "resume: restored special actor $actor"
        Wait-TestLog $script:client Second "QA floor $level .*body=$actor count=1 partner=1"
        Send-RunCommand 15 4 Second
        Wait-TestLog $script:client Second 'QA restored ammo=1'
        if ((Read-RunLog Host) -match 'team resumed at frame[\s\S]*ROOM sent: room -1') { throw 'Host returned to menu' }
        return
    }
    if ($Stress) {
        Start-RunPair 96
        if (!(Wait-RunPair 'QA floor 96 .* count=1 partner=1')) { throw 'No live pair on 96' }
        foreach ($step in @(
            @(4,0,'Both','QA action 4 prepared','Both'),
            @(15,1,'Both','QA masks ok','Both'),
            @(15,2,'First','QA audit ok','First'),
            @(16,1,'Host','QA vote pending','First'),
            @(16,1,'First','team paused at frame','Both'),
            @(16,0,'First','team resumed at frame','Both'),
            @(19,0,'Both','QA hit attributed','Both'),
            @(19,1,'Both','QA reliable punch','Both'),
            @(19,2,'Both','QA moving shot','Host'),
            @(17,0,'First','partner died','Host'),
            @(18,0,'First','QA spectator stayed down','First'),
            @(17,0,'Host','partner died','First'),
            @(18,1,'Host','QA floor 96 .* count=1 partner=1','Both')
        )) {
            Set-RunMarker
            Send-RunCommand $step[0] $step[1] $step[2]
            if (!(Wait-RunPair $step[3] 14 $step[4])) {
                Write-Host ([TestWindows]::Describe($script:server)) ([TestWindows]::Describe($script:client))
                throw "Stress failed $step"
            }
            if ($step[3] -eq 'team paused at frame') { Start-Sleep -Milliseconds 1600 }
            if ($step[3] -eq 'QA moving shot' -and ((Read-RunLog Host) -notmatch 'QA received moving bullet steps=[1-5][\s\S]*QA moving shot' -or (Read-RunLog First) -notmatch 'QA fired moving bullet')) {
                throw 'No advancing shot before kill'
            }
            if ($step[3] -eq 'team resumed at frame') {
                foreach ($peer in 'Host','First') {
                    $text = Read-RunLog $peer
                    if ($text -notmatch 'team paused at frame (\d+)[\s\S]*team resumed at frame \1\b') { throw "$peer moved during pause" }
                    if ($text -match 'team resumed at frame[\s\S]*ROOM (sent: room|from host: room) -1') { throw "Unwanted reset on $peer" }
                }
            }
            Write-Host "PASS $step"
        }
        foreach ($peer in 'Host','First') {
            if ((Read-RunLog $peer) -match 'team resumed at frame[\s\S]*ROOM (sent: room|from host: room) -1') { throw "Unexpected menu after resume on $peer" }
        }
        return
    }
    if ($Races) { Invoke-RaceChecks; return }
    if ($Encounters) { Invoke-BossChecks; return }
    $routes = [ordered]@{
        '89'=89,90,89,91; '92'=92,93; '94'=94,95; '96'=96,97,96; '98'=98,99
        '101'=101,102,101,103; '104'=104,105; '106'=106,107,108,109,110,111
        '112'=112,113,112,114; '119'=119,120; '115'=115,116,115,117,115,118
        '121'=121,122,123,121; '124'=124,125,126,161,163; '128'=128,129,130
        '132'=132,133,134; '135'=135,136,137; '138'=138; '139'=139,140
        '141'=141,142; '143'=143,144; '149'=149; '150'=150; '148'=148; '154'=154,155,156
        '145'=145,146; '1128'=128,162,129,131; '1101'=101,103
    }
    $failed = 0
    $restartPair = $true
    $summary = "$run\campaign.csv"
    foreach ($key in $routes.Keys) {
        if ($Chapters.Count -and [int]$key -notin $Chapters) { continue }
        $firstFloor = $true
        foreach ($target in $routes[$key]) {
            if (Test-Path -LiteralPath "$run\cancel") { throw 'Stopped between rooms' }
            if ($restartPair) {
                Start-RunPair ([int]$key)
                $restartPair = $false
            } else {
                Set-RunMarker
                if ($firstFloor) { Send-RunCommand 1 ([int]$key) } else { Send-RunCommand 2 $target }
            }
            $match = "QA floor $target epoch=(\d+) body=(\w+) count=(\d+) partner=(\d+) enemies=(\d+) bosses=(\d+) at=(-?\d+),(-?\d+) ids=([,\d]*)"
            $passed = Wait-RunPair $match 12
            $a = (Read-RunLog Host).Substring($script:qaOffsetA)
            $b = (Read-RunLog First).Substring($script:qaOffsetB)
            $mode = if ($firstFloor) { 'entry' } elseif ($a -match 'QA gate') { 'gate' } else { 'route' }
            $one = [regex]::Match($a,$match).Groups
            $two = [regex]::Match($b,$match).Groups
            $difference = @()
            if ($passed) {
                $difference = @($one[9].Value.Split(',') | Where-Object { $_ -and $_ -notin $two[9].Value.Split(',') })
                $passed = !$difference.Count -and $one[1].Value -eq $two[1].Value -and $one[3].Value -eq '1' -and $two[3].Value -eq '1' -and $two[5].Value -eq '0' -and $two[6].Value -eq '0'
            }
            $row = [pscustomobject]@{chapter=$key;room=$target;mode=$mode;pass=$passed;epoch=$one[1].Value;host=$one[2].Value;client=$two[2].Value;missing=$difference -join ',';bosses=$one[6].Value}
            $row | Export-Csv -Append -LiteralPath $summary
            Write-Host "Room $target $mode pass=$passed $($row.host) $($row.client) unmatched=$($row.missing)"
            if (!$passed) {
                $failed++
                foreach ($side in 'Host','First') {
                    Get-Content "$run\$side\coop_log.txt" -Tail 6
                    $process = if ($side -eq 'Host') { $script:server } else { $script:client }
                    $description = [TestWindows]::Describe($process)
                    Add-Content -LiteralPath "$run\windows.log" -Value "$target $side $description"
                    if ($description -match 'ERROR|Error|Ошибка') { Write-Host $description }
                }
                $restartPair = $true
                break
            }
            $firstFloor = $false
        }
    }
    if ($failed) { throw "$failed chapter checks failed" }
}

function Invoke-RaceChecks {
    Start-RunPair 96
    if (!(Wait-RunPair 'QA floor 96 .* count=1 partner=1')) { throw 'No live pair on 96' }
    $failure = @()
    foreach ($act in 4,5,6,7,8,9,10,11,12) {
        Set-RunMarker
        $who = 'Both'
        if ($act -eq 7) { $who = 'First' }
        Send-RunCommand $act 0 $who
        $pattern = "QA action $act "
        if ($act -ge 11) { $pattern = 'QA floor 97 .* count=1 partner=1' }
        if (!(Wait-RunPair $pattern 12 $who)) {
            Write-Host ([TestWindows]::Describe($script:server)) ([TestWindows]::Describe($script:client))
            throw "Timeout at action $act"
        }
        $a = (Read-RunLog Host).Substring($script:qaOffsetA)
        $b = (Read-RunLog First).Substring($script:qaOffsetB)
        $hits = @([regex]::Matches($a + $b,"QA action $act (.*)") | ForEach-Object { $_.Groups[1].Value.Trim() })
        $wins = @($hits | Where-Object { $_ -match 'won=1' }).Count
        Write-Host "Action $act $hits"
        if ($act -in 5,7,8,10,11,12) {
            if ($b -notmatch "QA input $act First" -or ($who -eq 'Both' -and $a -notmatch "QA input $act Host")) {
                throw "Not all expected players submitted input at action $act"
            }
            $diffMs = $null
            if ($who -eq 'Both') {
                $stamp = '(?m)^([0-9:.]+) gml: QA input ' + $act + ' '
                $hostAt = [timespan]::Parse([regex]::Match($a,$stamp).Groups[1].Value,[cultureinfo]::InvariantCulture)
                $guestAt = [timespan]::Parse([regex]::Match($b,$stamp).Groups[1].Value,[cultureinfo]::InvariantCulture)
                $diffMs = [math]::Abs(($hostAt-$guestAt).TotalMilliseconds)
                $diffMs = [math]::Min($diffMs,86400000 - $diffMs)
                if ($LagMs -gt 0 -and $diffMs -ge $LagMs) { $failure += $act }
            }
            $result = if ($act -lt 11) { $hits -join ' | ' } else { 'Both on floor 97' }
            [pscustomobject]@{action=$act;inputs=$who;gapMs=$diffMs;lagMs=$LagMs;lossPct=$LossPct;result=$result} |
                Export-Csv -Append -LiteralPath "$run\actions.csv"
        }
        if ($act -in 5,7,10 -and $wins -ne 1) { $failure += $act }
        if ($act -eq 8 -and $wins -ne 2) { $failure += $act }
        if ($act -eq 12) {
            foreach ($log in $a,$b) {
                if ([regex]::Matches($log,'floor restart \(both players dead\)').Count -ne 1) { $failure += $act }
            }
        }
    }
    if ($failure.Count) { throw "Conflicting results at actions $failure" }
}

function Invoke-BossChecks {
    $scenes = [ordered]@{
        '89'  = @(89,90,89,91)
        '96'  = @(96,97,96)
        '106' = @(106,110,111)
        '121' = @(121,122,123,121)
        '124' = @(124,125,126,161)
        '128' = @(128,129,130)
        '132' = @(132,133,134)
        '135' = @(135,136,137)
        '138' = @(138)
        '141' = @(141,142)
        '143' = @(143,144)
        '1101' = @(101,103)
    }
    $tests = @{
        91=@('objHobo','','gone')
        96=@('objBoss1','QA engaged','QA producer cleared')
        111=@('objBoss2','QA engaged','gone')
        121=@('objBoss3','','QA van cleared')
        161=@('objBoss1Undead','QA undead finished','')
        130=@('objChief','QA engaged','QA chief down')
        134=@('objClubOwner','QA club ready','gone')
        138=@('objSushiGuy','QA sushi finished','')
        136=@('objBoss4','QA engaged','QA mansion cleared')
        137=@('objOldman','QA balcony ending','')
        142=@('objCEO','QA Jacket engaged','QA Jacket cleared')
        144=@('objJanitor','QA janitor finished','')
        103=@('objJonesBoss','QA Jones unlocked','QA Jones cleared')
    }
    $failed = 0
    $fresh = $true
    foreach ($key in $scenes.Keys) {
        if ($JacketLoss -and $key -ne '141') { continue }
        if ($Chapters.Count -and [int]$key -notin $Chapters) { continue }
        $first = $true
        $routeStep = 0
        foreach ($target in $scenes[$key]) {
            if (Test-Path -LiteralPath "$run\cancel") { throw 'Stopped between encounters' }
            $name = 'entry'
            $idList = @()
            $detail = ''
            try {
                if ($fresh) { Start-RunPair ([int]$key); $fresh = $false }
                else {
                    Set-RunMarker
                    if ($first) { Send-RunCommand 1 ([int]$key) }
                    elseif ($target -eq 144) {
                        Send-RunCommand 13 0 First
                        if (!(Wait-RunPair 'host: partner used objManhole' 8 Host)) { throw 'Missing manhole request' }
                    } else { Send-RunCommand 2 $target }
                }
                $kind = if ($target -eq 124) { '[01]' } else { '1' }
                if (!(Wait-RunPair "QA floor $target .* count=1 partner=$kind" 14)) { throw "No pair on $target" }
                $first = $false
                if (!$tests.ContainsKey($target)) { continue }
                if ($target -in 96,121 -and $routeStep -ne $scenes[$key][-2]) { continue }
                $name,$phase,$result = $tests[$target]
                Set-RunMarker
                $branch = if ($JacketLoss) { 1 } else { 0 }
                Send-RunCommand 20 $branch Both
                $spawnLimit = if ($target -eq 121) { 47 } else { 15 }
                if (!(Wait-RunPair "QA boss $name nid=" $spawnLimit Host)) { throw "Missing $name" }
                $a = (Read-RunLog Host).Substring($script:qaOffsetA)
                $nid = [regex]::Match($a,"QA boss $name nid=(\d+)").Groups[1].Value
                if (!(Wait-RunPair "QA copy $nid " 4 First)) { throw "No client copy of $name $nid" }
                if ($target -eq 142) {
                    if (!(Wait-RunPair 'QA CEO ready' 10 Host)) { throw 'No CEO dialogue' }
                    Send-RunCommand (20 + [math]::Floor([int]$nid / 10000)) ([int]$nid % 10000) First
                    if (!(Wait-RunPair 'QA guest knife' 4 First)) { throw 'No knife' }
                }
                $limit = if ($target -eq 103) { 65 } elseif ($target -eq 136) { 45 } else { 26 }
                if ($phase -and !(Wait-RunPair $phase $limit Host)) { throw "No phase $phase" }
                if ($target -eq 111) {
                    Send-RunCommand 17 0 Host
                    if (!(Wait-RunPair 'partner died in rmPhoneHomUpstairs' 7 First)) { throw 'No remote host death at Biker' }
                    Send-RunCommand 18 0 Host
                    if (!(Wait-RunPair 'QA spectator stayed down' 8 Host)) { throw 'Host did not stay down at Biker' }
                    if (!(Wait-RunPair 'QA Biker targeting guest' 3 Host)) { throw 'Biker did not target the survivor' }
                }
                if ($target -eq 103 -and !(Wait-RunPair $phase 4 First)) { throw 'Jones locked guest' }
                if ($target -eq 161 -and !(Wait-RunPair 'client: morgue scene completed' 4 First)) { throw 'Guest morgue state missing' }
                if ($target -eq 144) {
                    if (!(Wait-RunPair 'host: partner used objLadder' 8 Host)) { throw 'Missing ladder request' }
                    if (!(Wait-RunPair 'QA floor 143 .* count=1 partner=1' 12)) { throw 'Missing return to janitors' }
                }
                if ($target -eq 142) {
                    $nid = [regex]::Match((Read-RunLog Host).Substring($script:qaOffsetA),'QA boss objPlayerBoss nid=(\d+)').Groups[1].Value
                    if (!$nid -or !(Wait-RunPair "QA copy $nid " 3 First)) { throw 'No Jacket copy' }
                    if ($JacketLoss) { $result = 'QA Jacket wounded' }
                }
                if ($result) {
                    if ($target -ne 121 -and !$JacketLoss) {
                        Send-RunCommand (20 + [math]::Floor([int]$nid / 10000)) ([int]$nid % 10000) First
                        if (!(Wait-RunPair 'QA guest (volley|bottle|knife)' 4 First)) { throw 'No volley' }
                        if ($target -eq 96) {
                            # The host can finish the first knockdown before the boss stands up again.
                            if (!(Wait-RunPair "QA boss objBoss1 nid=(?!$nid )|QA producer finish" 18 Host)) { throw 'Producer stuck after knockdown' }
                            $phaseLog = (Read-RunLog Host).Substring($script:qaOffsetA)
                            if ($phaseLog -notmatch 'QA producer finish') {
                                $nid = [regex]::Matches($phaseLog,'QA boss objBoss1 nid=(\d+)')[-1].Groups[1].Value
                                Send-RunCommand (20 + [math]::Floor([int]$nid / 10000)) ([int]$nid % 10000) First
                            }
                        }
                    }
                    if ($result -eq 'gone') {
                        if (!(Wait-RunPair "QA removed $nid " 7 First)) { throw "Target $nid still visible" }
                        if ($target -eq 111 -and !(Wait-RunPair 'QA guest cleared Biker' 5 Host)) { throw 'No solo guest clear' }
                    } elseif (!(Wait-RunPair $result $([math]::Max(32,$limit)) Host)) { throw "Missing $result" }
                }
                if ($target -eq 103) {
                    Send-RunCommand 14 0 First
                    if (!(Wait-RunPair 'host: partner used objLadder' 8 Host)) { throw 'Missing sewer ladder request' }
                    if (!(Wait-RunPair 'QA floor 101 .* count=1 partner=1' 12)) { throw 'Missing return from sewer' }
                }
                if ($target -eq 142 -and !(Wait-RunPair "client: Jacket outcome wounded=$branch" 5 First)) { throw 'Missing Jacket outcome' }
                Start-Sleep -Milliseconds 500
                $a = (Read-RunLog Host).Substring($script:qaOffsetA)
                $b = (Read-RunLog First).Substring($script:qaOffsetB)
                if ($b -match 'QA duplicate AI') { throw 'Client spawned AI' }
                $idList = @([regex]::Matches($a,'QA boss (\w+) nid=(\d+)') | ForEach-Object { $_.Groups[1].Value + '/' + $_.Groups[2].Value } | Sort-Object -Unique)
                foreach ($entry in $idList) {
                    $entity = $entry.Split('/')[1]
                    if ($b -notmatch "QA copy $entity ") { throw "Unmatched $entry" }
                }
                if ($target -eq 136 -and (@($idList -like 'objPanther/*').Count -ne 2 -or !($idList -like 'objBodyguard/*') -or $a -notmatch 'QA guard')) { throw 'Incomplete guard wave' }
                if ($target -eq 144 -and @($idList -like 'objJanitor/*').Count -ne 2) { throw 'Missing janitor' }
                if ($target -eq 142 -and !($idList -like 'objPlayerBoss/*')) { throw 'No Jacket' }
                $detail = "$phase $result".Trim()
                $ok = $true
            } catch {
                $detail = $_.Exception.Message
                $failed++
                $ok = $false
                $fresh = $true
                foreach ($p in $script:server,$script:client) {
                    if ($null -ne $p) {
                        $diag = [TestWindows]::Describe($p)
                        Add-Content -LiteralPath "$run\windows.log" -Value "$target $diag"
                        if ($diag -match 'ERROR|Error|Ошибка') { Write-Host $diag }
                    }
                }
            } finally { $routeStep = $target }
            Write-Host "Encounter $target $name pass=$ok $detail $idList"
            [pscustomobject]@{chapter=$key;room=$target;test=$name;pass=$ok;phase=$detail;matched=$idList -join ','} | Export-Csv -Append -LiteralPath "$run\encounters.csv"
            if (!$ok) { break }
            Send-RunCommand 0 0 First
        }
    }
    if ($failed) { throw "$failed encounters failed" }
}
