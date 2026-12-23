#!/usr/bin/env pwsh
# PowerShell equivalent of run-crabapple.sh, for use outside MSYS2/mintty.

if (-not $env:CRABAPPLE) {
    $env:CRABAPPLE = Split-Path -Parent $PSScriptRoot
}

$picocom = Join-Path $env:CRABAPPLE 'picocom\picocom.exe'

Set-Location $env:CRABAPPLE

& $picocom `
    -b 230400 `
    -f n `
    --imap crcrlf `
    --send-cmd "bash.exe ./picocom/send-paced.sh" `
    /dev/ttyS12
