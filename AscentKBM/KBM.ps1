param([Parameter(Mandatory)][ValidateSet('Apply','Revert','Launch','Check')][string]$Action)
$ErrorActionPreference = 'Stop'
# Only accept the exact Win64 CL 69749 executable and known patch states.
$root = Split-Path -Parent $PSScriptRoot
$bin = Join-Path $root 'TheAscent\Binaries\Win64'
$exe = Join-Path $bin 'TheAscent-Win64-Shipping.exe'
$backup = "$exe.bak-prekbmcoop"
$clean = 'C0747FD2FA2912D0B4BB57E754CA58D2BB988F3795D822C6C2EEBF490D1551DE'
$axis = '80BBE1F430E5EE0F39D2A9CAFA04A0A9B2079321676A1A6C92FA7156424B225C'
$patched = 'EF3F23646A27CC026B1D8D08B16733ADFF205706FF8C8688DBA7B5862D65A15E'
function HashFile($path) { (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash }
function CheckClosed {
    if (Get-Process -Name 'TheAscent-Win64-Shipping','TheAscent' -ErrorAction SilentlyContinue) {
        throw 'Close The Ascent first.'
    }
}
CheckClosed
if (-not (Test-Path -LiteralPath $exe -PathType Leaf)) {
    throw 'Place the AscentKBM folder next to TheAscent.exe in the game install directory.'
}
$current = HashFile $exe
if ($current -notin @($clean,$axis,$patched)) { throw ('Unsupported SHA256 ' + $current + '. Only the documented CL 69749 build is supported. No changes made.') }
if ($Action -eq 'Revert' -and $current -eq $clean) { Write-Host 'Already clean.'; return }
if (-not (Test-Path -LiteralPath $backup)) {
    if ($Action -ne 'Apply' -or $current -ne $clean) {
        throw 'Missing clean backup. Restore the original game through your store before applying.'
    }
    $tempBackup = "$backup.$([guid]::NewGuid()).tmp"
    try {
        [IO.File]::Copy($exe,$tempBackup,$false)
        if ((HashFile $tempBackup) -ne $clean) { throw 'Backup verification failed.' }
        [IO.File]::Move($tempBackup,$backup)
    } finally { if (Test-Path -LiteralPath $tempBackup) { [IO.File]::Delete($tempBackup) } }
    Write-Host "Created clean backup at $backup"
}
if ((HashFile $backup) -ne $clean) { throw 'Expected the verified original .bak-prekbmcoop backup.' }
if ($Action -in @('Launch','Check')) {
    if ($current -ne $patched) { throw 'Patch is not installed. Run Apply first.' }
    Write-Host 'Patch and original backup verified.'
    if ($Action -eq 'Launch') { Start-Process -FilePath $exe -WorkingDirectory $bin }
    return
}
$target = if ($Action -eq 'Apply') { $patched } else { $clean }
if ($current -ne $target) {
    $tmp = "$exe.$([guid]::NewGuid()).tmp"
    try {
        [IO.File]::Copy($backup,$tmp,$false)
        if ($target -eq $patched) {
            $stream = [IO.File]::Open($tmp,'Open','ReadWrite','None')
            try {
                # Viewport predicate returns false. Controller InputKey always takes
                # the existing forward branch to RVA 0x11AD4C1 (7E 42 -> EB 42).
                $stream.Position = 0x11DD1E0
                $stream.Write([byte[]](0x31,0xC0,0xC3),0,3)
                $stream.Position = 0x11ACA7D
                $stream.WriteByte(0xEB)
                $stream.Flush($true)
            } finally { $stream.Dispose() }
        }
        if ((HashFile $tmp) -ne $target) { throw 'Staged hash mismatch.' }
        CheckClosed
        if ((HashFile $exe) -ne $current) { throw 'Game changed during staging.' }
        $previous = "$tmp.previous"
        [IO.File]::Replace($tmp,$exe,$previous)
        if ((HashFile $previous) -ne $current -or (HashFile $exe) -ne $target) { throw "Unexpected replacement. Previous file retained at $previous" }
        [IO.File]::Delete($previous)
    } finally { if (Test-Path -LiteralPath $tmp) { [IO.File]::Delete($tmp) } }
}
if ((HashFile $exe) -ne $target) { throw 'Installed hash mismatch.' }
Write-Host "$Action verified $target"
