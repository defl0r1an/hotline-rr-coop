param(
    [int]$HostLevel = 121,
    [int]$TestAuto = 1,
    [string]$TestTarget = "",
    [int]$DurationSec = 22
)

# Reuse the isolated, silent second-monitor runner. The playable folders retain their own settings.
& "$PSScriptRoot\test_rejoin.ps1" -Scenario -HostLevel $HostLevel -TestAuto $TestAuto `
    -TestTarget $TestTarget -DurationSec $DurationSec -LagMs 0 -LossPct 0 -Port 27515
