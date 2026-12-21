# Package only distributable files. Never stage a copy of the user's Music junction or live coop.ini.
param(
    [ValidatePattern('^[a-zA-Z0-9_-]+$')][string]$Suffix,
    [switch]$UpdateOnly
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$game = Join-Path $root '_work\game'
$dist = Join-Path $root '_dist'
$name = 'Hotline_Miami_Super_RR_Coop'
if ($Suffix) { $name += "_$Suffix" }
if ($UpdateOnly) { $name += '_update' }
$dest = Join-Path $dist "$name.zip"
if (!(Test-Path -LiteralPath $dist)) { New-Item -ItemType Directory -Path $dist | Out-Null }
$temp = Join-Path $dist ("$name-" + [Guid]::NewGuid().ToString('N') + '.partial')
$files = [ordered]@{}
foreach ($leaf in 'data.win','SuperRRCoop.dll') {
    $files[$leaf] = Join-Path $game $leaf
}
if (!$UpdateOnly) {
    foreach ($leaf in 'Hotline Miami Super R-R.exe','AlienInMiami.dll','CleanMem.dll','LowPassFilter.dll',
                      'sndfile.dll','coop_firewall.bat','coop_firewall.ps1') {
        $files[$leaf] = Join-Path $game $leaf
    }
    $files['coop.ini'] = Join-Path $PSScriptRoot 'coop.ini.example'
    $music = Join-Path $root '_backup_original\Music'
    if (!(Test-Path -LiteralPath $music)) { $music = Join-Path $game 'Music' }
    $tracks = @(Get-ChildItem -LiteralPath $music -Recurse -File -Filter '*.ogg' | Sort-Object FullName)
    if (!$tracks.Count) { throw 'Music is missing.' }
    foreach ($track in $tracks) {
        $relative = $track.FullName.Substring($music.Length + 1).Replace('\','/')
        $files["Music/$relative"] = $track.FullName
    }
    $notice = 'PLEASE DONT DELETE ANY OF THIS OR CHANGING NAME OF THE FOLDER!.txt'
    if (Test-Path -LiteralPath "$music\$notice") { $files["Music/$notice"] = "$music\$notice" }
}

Add-Type -AssemblyName System.IO.Compression.FileSystem
Add-Type -AssemblyName System.IO.Compression
try {
    $zip = [IO.Compression.ZipFile]::Open($temp, [IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($entry in $files.GetEnumerator()) {
            [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $entry.Value, $entry.Key) | Out-Null
        }
    } finally { $zip.Dispose() }
    $zip = [IO.Compression.ZipFile]::OpenRead($temp)
    try {
        if ($zip.Entries.Count -ne $files.Count) { throw 'Unexpected archive contents.' }
        foreach ($entry in $zip.Entries) {
            $stream = $entry.Open()
            try { $actual = (Get-FileHash -InputStream $stream -Algorithm SHA256).Hash }
            finally { $stream.Dispose() }
            if ($actual -ne (Get-FileHash -LiteralPath $files[$entry.FullName] -Algorithm SHA256).Hash) {
                throw "Archive verification failed for $($entry.FullName)"
            }
        }
    } finally { $zip.Dispose() }
    if (Test-Path -LiteralPath $dest) {
        [IO.File]::Replace($temp, $dest, "$temp.previous")
        Remove-Item -LiteralPath "$temp.previous" -Force
    } else {
        [IO.File]::Move($temp, $dest)
    }
    Write-Host "Verified $($files.Count) files in $dest"
} finally {
    if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Force }
}
