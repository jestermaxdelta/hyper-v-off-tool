# Load only the decision logic and text formatter. No engine, UI, clipboard or system calls.
$ErrorActionPreference = 'Stop'
$path = Join-Path (Split-Path $PSScriptRoot) 'outputs/HyperV-Off-Console.ps1'
$ast = [Management.Automation.Language.Parser]::ParseFile($path, [ref]$null, [ref]$null)
foreach ($name in 'Invoke-CancelRestart','Get-SupportText') {
    $fn = $ast.Find({
        param($n)
        $n -is [Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq $name
    }, $true)
    Set-Item -Path "Function:$name" -Value $fn.Body.GetScriptBlock()
}
function Request-RestartDeferral {
    if ($script:mode -eq 'unavailable') { throw 'Unavailable' }
    return ($script:mode -eq 'ok')
}
function Add-UiEvent { param($Level,$Code,$Message,$ActionRequired) $script:codes += $Code }
function Show-Toast { param($Text,$Tone) $script:toast = $Text }
function Update-View {}
foreach ($script:mode in 'ok','denied','unavailable') {
    $script:codes = @()
    $script:toast = ''
    Invoke-CancelRestart
    if ($mode -eq 'ok') {
        if (($codes -join ',') -ne 'RESTART_CANCELLED' -or $toast -notmatch 'postponed') { throw 'Missing success' }
    } elseif (($codes -join ',') -ne 'RESTART_DEFERRAL_FAILED' -or $toast -notmatch 'may still happen') {
        throw 'Failed deferral did not warn'
    }
}
$script:snapshot = $null
$script:state = $null
$demo = (1..8 | ForEach-Object { '123456' }) -join '-'
$script:events = @([pscustomobject]@{ Code='TEST'; Message=$demo; ActionRequired=$demo.Replace('-','') })
$text = Get-SupportText
if ($text.Contains('123456') -or -not $text.Contains('[redacted]')) { throw 'Recovery digits exposed' }
